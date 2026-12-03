/*
 * ShellTV 缺失 / 版本过低提示 + 下载安装对话框（2026-11-23 用户要求）。
 * 海报点击确认时检测 shelltv：
 *   1) channel.getShelltvVersionCode 取版本号（未安装 -1）；
 *   2) 未安装或版本 < kShelltvMinVersionCode 弹此框（versionTooOld 区分文案）；
 *   3) channel.fetchShelltvLatestRelease 从 gitee releases（shelltv/ShellTV）
 *      取最新版本与下载地址（2026-12-03 用户要求，原 hellovpn changelog
 *      接口弃用），用户确认后直接下载该最新版；
 *   4) HttpClient 下载 APK（进度条）；
 *   5) 下载完成 → 统一安装卡片（apk_install_card.dart，2026-11-24 用户要求
 *      「shelltv 的安装界面也转到这里」）：应用信息/安装进度/结果全部由
 *      卡片承载，与本机目录/局域网推送/系统外部 intent 同一界面。
 * 2026-11-23 改版：弹窗壳与按钮统一走 app_prompts.dart 模板
 * （雾面玻璃 + 主题焦点胶囊按钮）；安装成功纯提示改用 AppToast。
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

enum _Stage {
  confirm,
  noPermission,
  fetchingUrl,
  downloading,
  failedUrl
}

class ShelltvInstallDialog extends StatefulWidget {
  final FLauncherChannel channel;

  /// true = 已安装但版本低于 kShelltvMinVersionCode，提示语走升级口径。
  final bool versionTooOld;

  /// true = 已安装但被停用（2026-11-23 db 盒实测：停用被当未安装引导装
  /// 旧版 → 系统拒绝降级 INSTALL_FAILED_VERSION_DOWNGRADE）。
  /// 此态只引导去设置页启用，不走下载安装流程。
  final bool disabled;

  const ShelltvInstallDialog({
    super.key,
    required this.channel,
    this.versionTooOld = false,
    this.disabled = false,
  });

  @override
  State<ShelltvInstallDialog> createState() => _ShelltvInstallDialogState();
}

class _ShelltvInstallDialogState extends State<ShelltvInstallDialog> {
  _Stage _stage = _Stage.confirm;
  int _received = 0;
  int? _total;
  // 2026-11-23 用户要求：下载安装前先检查「安装未知应用」权限；
  // 已引导进系统设置、轮询等待授权期间为 true（body 显示等待提示）。
  bool _waitingGrant = false;
  // 2026-11-24 安装/结果阶段已迁到统一安装卡片，降级专门文案由卡片
  // statusMessage 原文承载（含 INSTALL_FAILED_VERSION_DOWNGRADE）。

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 2026-11-23 用户指正：已停用走独立提示（去设置启用），不进安装流程。
    if (widget.disabled) {
      return AppConfirmDialog(
        title: l10n.shelltvDisabled,
        body: Text(l10n.shelltvDisabledMessage,
            style: const TextStyle(
                color: Colors.white70, fontSize: 13, height: 1.5)),
        actions: [
          AppPillButton(
              label: l10n.openSettingsAction,
              primary: true,
              autofocus: true,
              onPressed: () {
                widget.channel.openAppInfo('cn.hellovpn.tvbox.shell');
                Navigator.of(context).pop();
              }),
          AppPillButton(
              label: l10n.closeLabel,
              onPressed: () => Navigator.of(context).pop()),
        ],
      );
    }
    return AppConfirmDialog(
      title: widget.versionTooOld
          ? l10n.shelltvVersionLow
          : l10n.shelltvNeedInstall,
      body: _body(l10n),
      actions: _actions(l10n),
    );
  }

  Widget _body(AppLocalizations l10n) {
    switch (_stage) {
      case _Stage.confirm:
        return widget.versionTooOld
            ? Text(l10n.shelltvVersionLowMessage,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 13, height: 1.5))
            : const SizedBox.shrink();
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
                    child: Text(l10n.shelltvWaitingPermission,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13))),
              ])
            : Text(l10n.shelltvNeedInstallPermission,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 13, height: 1.5));
      case _Stage.fetchingUrl:
        return Row(children: [
          const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white54)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(l10n.shelltvFetchingUrl,
                  style: const TextStyle(color: Colors.white70, fontSize: 13))),
        ]);
      case _Stage.downloading:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.shelltvDownloading,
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
      case _Stage.failedUrl:
        return Text(l10n.shelltvUrlFailed,
            style: const TextStyle(color: Colors.white70, fontSize: 13));
    }
  }

  List<Widget> _actions(AppLocalizations l10n) {
    switch (_stage) {
      case _Stage.confirm:
        return [
          AppPillButton(
            label: l10n.cancel,
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
          AppPillButton(
              label: l10n.installAction,
              primary: true,
              onPressed: _startDownload),
        ];
      case _Stage.noPermission:
        return [
          AppPillButton(
            label: l10n.cancel,
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
          AppPillButton(
              label: l10n.openSettingsAction,
              primary: true,
              onPressed: _openPermissionSettings),
        ];
      case _Stage.failedUrl:
        return [
          AppPillButton(
            label: l10n.cancel,
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
          AppPillButton(
              label: l10n.retry, primary: true, onPressed: _startDownload),
        ];
      case _Stage.fetchingUrl:
      case _Stage.downloading:
        return const [];
    }
  }

  Future<void> _startDownload() async {
    // 2026-11-23 用户要求：下载安装前先检查「安装未知应用」权限，未授权先引导开启。
    final granted = await context.read<InstallService>().canInstallPackages();
    if (!mounted) return;
    if (!granted) {
      setState(() => _stage = _Stage.noPermission);
      return;
    }
    setState(() => _stage = _Stage.fetchingUrl);
    // 2026-12-03 用户要求：改从 gitee releases（shelltv/ShellTV）取最新版本
    // 与下载地址（原 hellovpn changelog 接口弃用）。流程：入口已按
    // kShelltvMinVersionCode 判版本过低才进此弹窗，用户同意后直接取
    // gitee 最新版下载，不再二次比对版本——否则入口门槛与远端最新不
    // 一致时会把用户卡在「提示过低 → 又说已是最新」的死路。
    final release = await widget.channel.fetchShelltvLatestRelease();
    if (!mounted) return;
    final url = release?["url"]?.toString() ?? "";
    if (url.isEmpty) {
      setState(() => _stage = _Stage.failedUrl);
      return;
    }
    final File? apk = await _download(url);
    if (!mounted) return;
    if (apk == null) {
      setState(() => _stage = _Stage.failedUrl);
      return;
    }
    // 2026-11-24 统一安装卡片：先关本引导弹窗，再弹卡片（rootNavigator
    // 全屏弹层）。顺序不能反——showDialog 的 useRootNavigator 默认 true，
    // 先弹卡片再 pop 会把刚 push 的卡片当根栈顶弹掉（db 盒实测：下载完
    // 收工但界面停在旧进度弹窗，卡片被自己 pop 掉）。
    Navigator.of(context, rootNavigator: true).pop();
    showApkInstallDialog(context, apk.path);
  }

  // 2026-11-23 用户要求：引导开启「安装未知应用」权限。
  // openUnknownSourcesSettings 的 await 在设置页刚覆盖时即返回（install_panel
  // 同款坑），返回时机不可控——轮询等授权，拿到即自动继续下载。
  Future<void> _openPermissionSettings() async {
    await context.read<InstallService>().openUnknownSourcesSettings();
    if (!mounted || _stage != _Stage.noPermission) return;
    setState(() => _waitingGrant = true);
    for (var i = 0; i < 375; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 800));
      if (!mounted || _stage != _Stage.noPermission) return;
      final granted = await context.read<InstallService>().canInstallPackages();
      if (!mounted || _stage != _Stage.noPermission) return;
      if (granted) {
        setState(() => _waitingGrant = false);
        await _startDownload();
        return;
      }
    }
    if (mounted) setState(() => _waitingGrant = false);
  }

  Future<File?> _download(String url) async {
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
    void dbg(String msg) => debugPrint('[shelltv-dl] $msg');
    try {
      client = HttpClient();
      dbg('getUrl $url');
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      _total = response.contentLength > 0 ? response.contentLength : null;
      dbg('headers status=${response.statusCode} total=$_total');
      if (response.statusCode != 200) return null;
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/shelltv_latest.apk');
      sink = file.openWrite();
      dbg('file=${file.path}');
      // 2026-11-24 db 盒实测三轮：CDN 发到 ~99.8% 后尾包不发不关流（甚至
      // trickle 几字节续命重置停滞计时），等 EOF 永不结束。看门狗三层：
      // 常规停滞 10s；进度 ≥99% 后 8s（trickle 不续命）；全程 150s 硬顶。
      final completer = Completer<bool>(); // true=收工(可能截断) false=出错
      var settled = false;
      void finish(String why, bool ok) {
        if (settled) return;
        settled = true;
        dbg('finish($why) ok=$ok received=$_received total=$_total');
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
      hardDeadline = Timer(const Duration(seconds: 150),
          () => finish('hard150s', true));
      sub = response.listen(
        (chunk) {
          sink!.add(chunk);
          _received += chunk.length;
          if (mounted) setState(() {});
          if (_total != null && _received >= _total!) {
            finish('full', true);
          } else if (_total != null && _received >= _total! * 0.99) {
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
      if (_total != null &&
          _total! >= 1048576 &&
          file.lengthSync() < _total! * 0.98) {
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
