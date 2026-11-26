/*
 * APK 安装器服务（2026-11-15）
 * 局域网推送 HTTP 服务器 + 安装相关 channel 封装。
 * 零原生依赖：HttpServer 纯 Dart，安装走 PackageInstaller session（MainActivity）。
 */

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:flauncher/flauncher_channel.dart';
import 'package:path/path.dart' as path;

class InstallService extends ChangeNotifier {
  final FLauncherChannel _channel;

  InstallService(this._channel);

  HttpServer? _server;

  /// 备份文件提供者（由 main.dart 注入 BackupService 的枚举逻辑）。
  /// /backups 与 /dl/<name> 路由只服务该列表内的文件，防路径穿越。
  Future<List<File>> Function()? backupFilesProvider;

  /// 形如 http://192.168.1.44:8686 的局域网地址，供电脑浏览器打开。
  String? serverUrl;
  String? lastError;

  // 接收上传状态
  bool receiving = false;
  int receivedBytes = 0;
  int? totalBytes;
  String? receivedApkPath;

  bool get isServerRunning => _server != null;

  // ---------- channel 封装 ----------

  Future<bool> canInstallPackages() => _channel.canInstallPackages();

  Future<bool> canReadExternalStorage() => _channel.canReadExternalStorage();

  /// true = 已即时授权（运行时弹窗允许），应立即刷新列表。
  Future<bool> grantStorageAccess() => _channel.grantStorageAccess();

  Future<bool> openUnknownSourcesSettings() => _channel.openInstallUnknownAppsSettings();

  Future<Map<dynamic, dynamic>?> getApkInfo(String path) => _channel.getApkInfo(path);

  Future<List<Map<dynamic, dynamic>>> listFiles(String path) => _channel.listFiles(path);

  Future<int> installApk(String path) => _channel.installApk(path);

  Future<Map<dynamic, dynamic>?> pollInstallResult() => _channel.pollInstallResult();

  // ---------- 局域网推送服务器 ----------

  Future<void> startServer() async {
    if (_server != null) return;
    lastError = null;
    int? port;
    for (var p = 8686; p < 8696; p++) {
      try {
        _server = await HttpServer.bind(InternetAddress.anyIPv4, p);
        port = p;
        break;
      } catch (_) {}
    }
    if (_server == null || port == null) {
      lastError = 'port-busy';
      notifyListeners();
      return;
    }
    serverUrl = '${await _lanUrl()}:$port';
    notifyListeners();
    _server!.listen(_handleRequest);
  }

  Future<String> _lanUrl() async {
    try {
      for (final iface in await NetworkInterface.list()) {
        for (final addr in iface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return 'http://${addr.address}';
          }
        }
      }
    } catch (_) {}
    return 'http://<box-ip>';
  }

  Future<void> _handleRequest(HttpRequest request) async {
    final path = request.uri.path;
    try {
      if (path == '/' || path == '/index.html') {
        request.response
          ..headers.contentType = ContentType.html
          ..write(_uploadPageHtml())
          ..close();
      } else if (path == '/backups') {
        await _handleBackupsPage(request);
      } else if (path.startsWith('/dl/') && request.method == 'GET') {
        await _handleBackupDownload(request, path.substring(4));
      } else if (path == '/upload' && request.method == 'POST') {
        await _handleUpload(request);
      } else {
        request.response.statusCode = HttpStatus.notFound;
        request.response.close();
      }
    } catch (e) {
      receiving = false;
      lastError = '$e';
      notifyListeners();
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        request.response.close();
      } catch (_) {}
    }
  }

  // ---------- 备份下载（手机浏览器取回备份） ----------

  Future<List<File>> _backupFiles() async {
    final provider = backupFilesProvider;
    if (provider == null) return const [];
    try {
      return await provider();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _handleBackupsPage(HttpRequest request) async {
    final files = await _backupFiles();
    final rows = StringBuffer();
    if (files.isEmpty) {
      rows.write('<p style="color:#777">暂无备份文件，请先在电视上「导出备份」。</p>');
    } else {
      for (final f in files) {
        final name = path.basename(f.path);
        final stat = await f.stat();
        final dt = stat.modified;
        final date =
            '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
            '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
        final kb = (stat.size / 1024).toStringAsFixed(1);
        rows.write('<li><div class="name">$name</div>'
            '<div class="meta">$date · ${kb}KB</div>'
            '<a class="dl" href="/dl/${Uri.encodeComponent(name)}">下载</a></li>');
      }
    }
    request.response
      ..headers.contentType = ContentType.html
      ..write('''<!DOCTYPE html>
<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>电视备份下载</title>
<style>
body{background:#111;color:#eee;font-family:sans-serif;margin:0;padding:24px}
h1{font-size:20px}
ul{list-style:none;padding:0}
li{background:#1d1d1d;border-radius:10px;padding:14px 16px;margin:10px 0;display:flex;flex-direction:column;gap:6px}
.name{font-size:15px;word-break:break-all}
.meta{color:#888;font-size:12px}
.dl{align-self:flex-start;background:#4caf50;color:#fff;text-decoration:none;padding:8px 22px;border-radius:8px;font-size:14px}
</style></head><body>
<h1>电视备份下载</h1>
<p style="color:#777;font-size:13px">点击「下载」取回备份文件。</p>
<ul>$rows</ul>
</body></html>''')
      ..close();
  }

  Future<void> _handleBackupDownload(HttpRequest request, String rawName) async {
    final name = Uri.decodeComponent(rawName).replaceAll(RegExp(r'[^\w.\-]'), '_');
    final files = await _backupFiles();
    File? target;
    for (final f in files) {
      if (path.basename(f.path) == name) {
        target = f;
        break;
      }
    }
    if (target == null || !await target.exists()) {
      request.response.statusCode = HttpStatus.notFound;
      request.response.close();
      return;
    }
    final stat = await target.stat();
    request.response.headers
      ..contentType = ContentType.json
      ..contentLength = stat.size
      ..set('Content-Disposition', 'attachment; filename="$name"');
    await target.openRead().pipe(request.response);
  }

  Future<void> _handleUpload(HttpRequest request) async {
    final name = (request.uri.queryParameters['name'] ?? 'pushed.apk')
        .replaceAll(RegExp(r'[^\w.\-]'), '_');
    receiving = true;
    receivedBytes = 0;
    final contentLength = request.contentLength;
    totalBytes = contentLength > 0 ? contentLength : null;
    notifyListeners();
    final tmp = File('${Directory.systemTemp.path}/push_$name');
    final sink = tmp.openWrite();
    await for (final chunk in request) {
      sink.add(chunk);
      receivedBytes += chunk.length;
      notifyListeners();
    }
    await sink.close();
    receiving = false;
    receivedApkPath = tmp.path;
    notifyListeners();
    request.response
      ..headers.contentType = ContentType.html
      ..write('''<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>已推送</title>
<style>
body{background:#111;color:#eee;font-family:sans-serif;display:flex;align-items:center;justify-content:center;height:100vh;margin:0}
.box{text-align:center}h1{color:#4caf50}
</style></head><body><div class="box">
<h1>✔ 推送成功</h1><p>$name</p><p>请在电视上确认${_isApkName(name) ? '安装' : '恢复备份'}</p>
</div></body></html>''')
      ..close();
  }

  // 2026-11-18 上传分流：.apk → 安装流程；其它（备份 .json）→ 恢复流程。
  static bool _isApkName(String name) => name.toLowerCase().endsWith('.apk');

  String _uploadPageHtml() => '''<!DOCTYPE html>
<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>APK 推送到盒子</title>
<style>
body{background:#111;color:#eee;font-family:sans-serif;display:flex;align-items:center;justify-content:center;height:100vh;margin:0}
.box{text-align:center;max-width:420px;padding:24px}
h1{font-size:22px}
.drop{border:2px dashed #555;border-radius:12px;padding:40px 20px;margin:20px 0;cursor:pointer}
.drop:hover{border-color:#4caf50}
#bar{height:8px;background:#333;border-radius:4px;overflow:hidden;margin-top:12px;display:none}
#fill{height:100%;width:0;background:#4caf50}
#status{margin-top:8px;color:#aaa;font-size:13px}
</style></head><body><div class="box">
<h1>文件推送到电视盒子</h1>
<div class="drop" id="drop">
<p>点击选择文件</p>
<p style="color:#777;font-size:12px">.apk 安装 · .json 恢复备份，或拖到这里</p>
</div>
<input type="file" id="file" accept=".apk,.json" style="display:none">
<div id="bar"><div id="fill"></div></div>
<div id="status"></div>
<p><a href="/backups" style="color:#4caf50;font-size:13px">→ 备份下载页（从电视取回备份）</a></p>
<script>
var drop=document.getElementById('drop'),file=document.getElementById('file'),
bar=document.getElementById('bar'),fill=document.getElementById('fill'),status=document.getElementById('status');
drop.onclick=function(){file.click()};
drop.ondragover=function(e){e.preventDefault()};
drop.ondrop=function(e){e.preventDefault();if(e.dataTransfer.files.length)send(e.dataTransfer.files[0])};
file.onchange=function(){if(file.files.length)send(file.files[0])};
function send(f){
 if(!/\\.(apk|json)\$/i.test(f.name)){status.textContent='请选择 .apk 或 .json 文件';return}
 bar.style.display='block';status.textContent=f.name+'（'+Math.round(f.size/1048576)+' MB）';
 var xhr=new XMLHttpRequest();
 xhr.open('POST','/upload?name='+encodeURIComponent(f.name));
 xhr.upload.onprogress=function(e){if(e.lengthComputable)fill.style.width=(e.loaded/e.total*100)+'%'};
 xhr.onload=function(){
  if(xhr.status===200){status.textContent='已推送成功，请在电视上确认（'+(/\\.apk\$/i.test(f.name)?'安装':'恢复备份')+'）';fill.style.width='100%'}
  else{status.textContent='推送失败：HTTP '+xhr.status}
 };
 xhr.onerror=function(){status.textContent='网络错误'};
 xhr.send(f);
}
</script>
</div></body></html>''';

  void consumeReceivedApk() {
    receivedApkPath = null;
    receivedBytes = 0;
    totalBytes = null;
    notifyListeners();
  }

  Future<void> stopServer() async {
    await _server?.close(force: true);
    _server = null;
    serverUrl = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stopServer();
    super.dispose();
  }
}
