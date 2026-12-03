/*
 * 66TV 自检升级对话框（2026-12-03 用户要求）。
 * 启动后从 gitee releases（shelltv/66TV）取最新发行版，比当前版本新则弹此框：
 *   1) 版本比对：tag（如 "9"、"1.1"）与本地 versionName（如 "1.0"）拆数字段
 *      逐项比，远端新才弹（测试发行 tag=9 > 本地 1.0）；
 *   2) 弹窗展示版本概要（release body，用户明确要求）；
 *   3) 同意升级 → 检查「安装未知应用」权限（未授权引导开启并轮询等待）→
 *      下载 APK（看门狗三层兜底，移植自 shelltv_install_dialog.dart 的
 *      _download——db 盒实测 CDN 尾包不发不关流，直接等 EOF 永不结束）；
 *   4) 下载完成 → 统一安装卡片（apk_install_card.dart），与本机目录/
 *      局域网推送/shelltv 同一界面。
 */

import 'dart:async';
import 'dart:io';

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/install_service.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flauncher/widgets/install/apk_install_card.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

/// 把 "9" / "1.0" / "v2.1.3" 这类字符串拆成数字段；无法解析返回 null。
List<int>? parseVersionParts(String s) {
  final m = RegExp(r'\d+(?:\.\d+)*').firstMatch(s);
  if (m == null) return null;
  return m.group(0)!.split('.').map(int.parse).toList();
}

/// remote 比 local 新才 true（逐项比，短者补 0）。
bool isVersionNewer(List<int> remote, List<int> local) {
  final len = remote.length > local.length ? remote.length : local.length;
  for (var i = 0; i < len; i++) {
    final r = i < remote.length ? remote[i] : 0;
    final l = i < local.length ? local[i] : 0;
    if (r != l) return r > l;
  }
  return false;
}

enum _Stage { confirm, noPermission, downloading, failed }

class AppUpdateDialog extends StatefulWidget {
  final FLauncherChannel channel;
  final String currentVersion;
  final String releaseName;
  final String releaseTag;
  final String notes;
  final String url;

  const AppUpdateDialog({
    super.key,
    required this.channel,
    required this.currentVersion,
    required this.releaseName,
    required this.releaseTag,
    required this.notes,
    required this.url,
  });

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  _Stage _stage = _Stage.confirm;
  int _received = 0;
  int? _total;
  // 引导进系统设置、轮询等待授权期间为 true（body 显示等待提示）。
  bool _waitingGrant = false;

  // 2026-12-03 mbox 实测（用户截图）：开机弹升级时 autofocus 被主页 grid
  // 夺走，弹窗成 orphan（焦点落在背后 SmartTube 卡片上）。照
  // apk_install_card.dart 的解法：显式 FocusNode + postFrame 两次
  // requestFocus 抢回 key focus。
  // 16:35 用户复测开机场景仍 orphan：grid 数据异步加载完（晚于两连抢）
  // 会再次偷焦——加 500ms 周期守卫 + 包住弹窗的 FocusScope 判断焦点
  // 是否还在弹窗内（用户在按钮间移动时不打扰，被偷到弹窗外才抢回）。
  late final FocusNode _actionFocus;
  late final FocusScopeNode _scopeNode;
  Timer? _focusGuard;

  @override
  void initState() {
    super.initState();
    _actionFocus = FocusNode(debugLabel: 'app-update-btn');
    _scopeNode = FocusScopeNode(debugLabel: 'app-update-dialog');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _grabFocus();
      Future.delayed(const Duration(milliseconds: 400), _grabFocus);
    });
    _focusGuard = Timer.periodic(const Duration(milliseconds: 500), (_) => _grabFocus());
  }

  @override
  void dispose() {
    _focusGuard?.cancel();
    _scopeNode.dispose();
    _actionFocus.dispose();
    super.dispose();
  }

  /// 焦点被偷到弹窗外时抢回本阶段默认按钮（TV ROM 上 dialog autofocus 不稳，
  /// 开机时主页 grid 加载完会偷焦）。用户在弹窗内移动焦点时不打扰。
  void _grabFocus() {
    if (!mounted || _stage == _Stage.downloading) return;
    if (_scopeNode.hasFocus) return;
    _actionFocus.requestFocus();
  }

  /// 切 stage 后重新抢焦点（noPermission/failed 的默认按钮换了实例）。
  void _toStage(_Stage s) {
    setState(() => _stage = s);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _grabFocus();
      Future.delayed(const Duration(milliseconds: 400), _grabFocus);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // FocusScope：周期守卫靠它判断焦点是否还在弹窗内。
    return FocusScope(
      node: _scopeNode,
      child: AppConfirmDialog(
        title: l10n.appUpdateTitle,
        body: _body(l10n),
        actions: _actions(l10n),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    switch (_stage) {
      case _Stage.confirm:
        // 2026-12-03 用户要求：版本概要（release body）必须展示。
        final notes = widget.notes.replaceAll('\r\n', '\n').trim();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${l10n.appUpdateCurrentLabel}：v${widget.currentVersion}    '
              '${l10n.appUpdateNewLabel}：${widget.releaseName}'
              '${widget.releaseTag.isNotEmpty && widget.releaseTag != widget.releaseName ? '（${widget.releaseTag}）' : ''}',
              style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
            ),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                l10n.appUpdateNotesLabel,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                notes,
                style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
            ],
          ],
        );
      case _Stage.noPermission:
        return _waitingGrant
            ? Row(children: [
                const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white54)),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(l10n.appUpdateWaitingPermission,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13))),
              ])
            : Text(l10n.appUpdateNeedPermission,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 13, height: 1.5));
      case _Stage.downloading:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.appUpdateDownloading,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (_total != null && _total! > 0) ? _received / _total! : null,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation(
                  Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 6),
            Text(
              _total != null
                  ? '${(_received / 1048576).toStringAsFixed(1)} / ${(_total! / 1048576).toStringAsFixed(1)} MB'
                  : '${(_received / 1048576).toStringAsFixed(1)} MB',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        );
      case _Stage.failed:
        return Text(l10n.appUpdateDownloadFailed,
            style: const TextStyle(color: Colors.white70, fontSize: 13));
    }
  }

  List<Widget> _actions(AppLocalizations l10n) {
    switch (_stage) {
      case _Stage.confirm:
        return [
          // 焦点默认落在「以后再说」：防止误按 OK 直接起下载安装。
          AppPillButton(
            label: l10n.appUpdateLater,
            autofocus: true,
            focusNode: _actionFocus,
            onPressed: () => Navigator.of(context).pop(),
          ),
          AppPillButton(
              label: l10n.appUpdateNow,
              primary: true,
              onPressed: _startDownload),
        ];
      case _Stage.noPermission:
        return [
          AppPillButton(
            label: l10n.cancel,
            autofocus: true,
            focusNode: _actionFocus,
            onPressed: () => Navigator.of(context).pop(),
          ),
          AppPillButton(
              label: l10n.openSettingsAction,
              primary: true,
              onPressed: _openPermissionSettings),
        ];
      case _Stage.failed:
        return [
          AppPillButton(
            label: l10n.cancel,
            autofocus: true,
            focusNode: _actionFocus,
            onPressed: () => Navigator.of(context).pop(),
          ),
          AppPillButton(
              label: l10n.retry, primary: true, onPressed: _startDownload),
        ];
      case _Stage.downloading:
        return const [];
    }
  }

  Future<void> _startDownload() async {
    // 升级安装前先检查「安装未知应用」权限，未授权先引导开启。
    final granted = await context.read<InstallService>().canInstallPackages();
    if (!mounted) return;
    if (!granted) {
      _toStage(_Stage.noPermission);
      return;
    }
    final File? apk = await _downloadApk(widget.url, (received, total) {
      if (!mounted) return;
      setState(() {
        _received = received;
        _total = total;
      });
    });
    if (!mounted) return;
    if (apk == null) {
      _toStage(_Stage.failed);
      return;
    }
    // 统一安装卡片：先关本引导弹窗，再弹卡片（rootNavigator 全屏弹层）。
    // 顺序不能反——先弹卡片再 pop 会把刚 push 的卡片当根栈顶弹掉。
    Navigator.of(context, rootNavigator: true).pop();
    showApkInstallDialog(context, apk.path);
  }

  // 引导开启「安装未知应用」权限。openUnknownSourcesSettings 的 await 在
  // 设置页刚覆盖时即返回，返回时机不可控——轮询等授权，拿到即自动继续下载。
  Future<void> _openPermissionSettings() async {
    await context.read<InstallService>().openUnknownSourcesSettings();
    if (!mounted || _stage != _Stage.noPermission) return;
    setState(() => _waitingGrant = true);
    for (var i = 0; i < 375; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 800));
      if (!mounted || _stage != _Stage.noPermission) return;
      final granted =
          await context.read<InstallService>().canInstallPackages();
      if (!mounted || _stage != _Stage.noPermission) return;
      if (granted) {
        setState(() => _waitingGrant = false);
        await _startDownload();
        return;
      }
    }
    if (mounted) setState(() => _waitingGrant = false);
  }

  // 2026-12-03 移植自 shelltv_install_dialog.dart 的 _download（含三层
  // 看门狗）。db 盒实测：CDN 发到 ~99.8% 后尾包不发不关流（甚至 trickle
  // 几字节续命重置停滞计时），等 EOF 永不结束。看门狗：常规停滞 10s；
  // 进度 ≥99% 后 8s（trickle 不续命）；全程 150s 硬顶。
  Future<File?> _downloadApk(
      String url, void Function(int received, int? total) onProgress) async {
    setState(() {
      _stage = _Stage.downloading;
      _received = 0;
      _total = null;
    });
    HttpClient? client;
    IOSink? sink;
    StreamSubscription<List<int>>? sub;
    Timer? stallTimer;
    Timer? nearDoneDeadline;
    Timer? hardDeadline;
    File? file;
    void dbg(String msg) => debugPrint('[app-update-dl] $msg');
    try {
      client = HttpClient();
      dbg('getUrl $url');
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      final total = response.contentLength > 0 ? response.contentLength : null;
      dbg('headers status=${response.statusCode} total=$total');
      if (response.statusCode != 200) return null;
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/app_update_latest.apk');
      sink = file.openWrite();
      dbg('file=${file.path}');
      final completer = Completer<bool>(); // true=收工(可能截断) false=出错
      var settled = false;
      var received = 0;
      void finish(String why, bool ok) {
        if (settled) return;
        settled = true;
        dbg('finish($why) ok=$ok received=$received total=$total');
        stallTimer?.cancel();
        nearDoneDeadline?.cancel();
        hardDeadline?.cancel();
        completer.complete(ok);
      }

      void armStall() {
        stallTimer?.cancel();
        stallTimer =
            Timer(const Duration(seconds: 10), () => finish('stall10s', true));
      }

      hardDeadline = Timer(
          const Duration(seconds: 150), () => finish('hard150s', true));
      sub = response.listen(
        (chunk) {
          sink!.add(chunk);
          received += chunk.length;
          onProgress(received, total);
          if (total != null && received >= total) {
            finish('full', true);
          } else if (total != null && received >= total * 0.99) {
            // 99% 后进入收工倒计时：后续 trickle chunk 不再重置它。
            nearDoneDeadline ??= Timer(
                const Duration(seconds: 8), () => finish('nearDone8s', true));
          } else {
            armStall();
          }
        },
        onError: (e) => finish('streamErr $e', false),
        onDone: () => finish('onDone', true),
        cancelOnError: true,
      );
      final ok = await completer.future;
      dbg('completer done, cancelling sub');
      try {
        await sub.cancel();
      } catch (e) {
        dbg('sub.cancel err: $e');
      }
      dbg('closing sink');
      try {
        await sink.close();
      } catch (e) {
        dbg('sink.close err: $e');
      }
      dbg('sink closed, size=${file.lengthSync()}');
      if (!ok) return null;
      // 截断嫌疑（差 >2%）：解析校验，过不了按失败走重试。
      if (total != null &&
          total >= 1048576 &&
          file.lengthSync() < total * 0.98) {
        final info = await widget.channel.getApkInfo(file.path);
        if (info == null) return null;
      }
      return file;
    } catch (_) {
      return null;
    } finally {
      stallTimer?.cancel();
      nearDoneDeadline?.cancel();
      hardDeadline?.cancel();
      try {
        await sink?.close();
      } catch (_) {}
      client?.close();
    }
  }
}
