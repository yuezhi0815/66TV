/*
 * 统一 APK 安装卡片（2026-11-24 用户要求：安装界面全系统统一用此版式）。
 * 版式仿系统安装器截图：居中玻璃卡片——标题 / 大图标 / 应用信息字段
 * （名称、包名、版本名、版本号、大小、SDK）/ 权限列表 / 底部取消+安装。
 *
 * 四个入口共用本卡片：
 *   1. 安装面板：本机目录 / 局域网推送 / 服务器应用列表 点选 apk 后；
 *   2. shelltv 安装：下载完成后（替代旧的内嵌安装阶段）；
 *   3. 系统外部 intent：ApkInstallActivity 接住 VIEW apk → 复制缓存 →
 *      Flutter consumePendingApkInstall 后弹出（见 flauncher.dart）。
 *
 * 状态机：loading（解析包信息）→ confirm → installing（session+轮询）
 * → done（成功/失败+原因）。安装流程与旧 install_panel 确认页一致
 * （InstallService.installApk + pollInstallResult）。
 */

import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/install_service.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum _InstallPhase { loading, confirm, installing, done }

/// 全屏遮罩 + 统一安装卡片。各入口统一入口函数。
Future<void> showApkInstallDialog(BuildContext context, String path) {
  return showDialog<void>(
    context: context,
    builder: (_) => ApkInstallCard(path: path),
  );
}

class ApkInstallCard extends StatefulWidget {
  final String path;

  const ApkInstallCard({super.key, required this.path});

  @override
  State<ApkInstallCard> createState() => _ApkInstallCardState();
}

class _ApkInstallCardState extends State<ApkInstallCard> {
  _InstallPhase _phase = _InstallPhase.loading;
  Map<dynamic, dynamic>? _info;
  int _size = 0;
  bool _failed = false;

  // done 态数据
  bool _doneSuccess = false;
  String _doneDetail = "";
  // 2026-11-24 兜底态：原生 session 不可用，已转交系统缺省安装界面
  // （用户在系统安装器里完成，结果不经由本卡片轮询）。
  bool _handedOff = false;

  // 2026-11-24 mbox 实测：showDialog 内 autofocus 会被 66TV 主页 grid 夺走
  // （CENTER 按键直达主页海报、误启动 shelltv），安装按钮用显式
  // FocusNode + postFrame requestFocus 抢回 key focus。
  late final FocusNode _installFocus;

  @override
  void initState() {
    super.initState();
    _installFocus = FocusNode(debugLabel: 'apk-install-btn');
    _load();
  }

  @override
  void dispose() {
    _installFocus.dispose();
    super.dispose();
  }

  /// 把 key focus 钉在安装按钮上（TV ROM 上 dialog 的 autofocus 不够稳）。
  void _grabInstallFocus() {
    if (!mounted || _phase != _InstallPhase.confirm) return;
    _installFocus.requestFocus();
  }

  Future<void> _load() async {
    int size = 0;
    try {
      size = await File(widget.path).length();
    } catch (_) {}
    final info = await context.read<InstallService>().getApkInfo(widget.path);
    if (mounted) {
      setState(() {
        _info = info;
        _size = size;
        _failed = info == null;
        _phase = info == null ? _InstallPhase.done : _InstallPhase.confirm;
        if (info == null) {
          _doneSuccess = false;
          _doneDetail = AppLocalizations.of(context)!.readApkFailed;
        }
      });
      if (info != null) {
        // 显式抢焦点：首帧一次 + 动画后再补一次（见 _installFocus 注释）。
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _grabInstallFocus());
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Future.delayed(const Duration(milliseconds: 400), _grabInstallFocus);
        });
      }
    }
  }

  Future<void> _startInstall() async {
    setState(() => _phase = _InstallPhase.installing);
    final installService = context.read<InstallService>();
    final sessionId = await installService.installApk(widget.path);
    if (!mounted) return;
    if (sessionId < 0) {
      // 2026-11-24 兜底链：原生 PackageInstaller 不可用（ROM 阉割安装
      // 模块 / session 创建被拒）→ 自动调起系统缺省安装界面。
      await _handoffToSystemInstaller();
      return;
    }
    var polls = 0;
    // ignore: prefer_final_locals
    Timer? timer;
    timer = Timer.periodic(const Duration(milliseconds: 700), (_) async {
      polls++;
      final result = await installService.pollInstallResult();
      if (!mounted) {
        timer?.cancel();
        return;
      }
      if (result != null) {
        final status = (result["status"] as num?)?.toInt() ?? -1;
        // status = -1 = STATUS_PENDING_USER_ACTION：原生层已拉起系统确认框，
        // 用户确认后系统会再发一次最终结果广播，此处继续等待。
        if (status == -1) return;
        timer?.cancel();
        // 2026-11-24 兜底链：被系统策略 block（典型=未知来源权限被关）
        // → 系统缺省安装界面自带授权引导，比干巴巴失败文案有用。
        if (status == 2) {
          await _handoffToSystemInstaller();
          return;
        }
        final detail = (result["statusMessage"] as String?) ?? "";
        final pkg = (result["packageName"] as String?) ?? "";
        if (status == 0) {
          _finish(true, "", pkg);
        } else {
          _finish(false, _failureText(status), detail);
        }
      } else if (polls > 430) {
        // ~5 分钟超时
        timer?.cancel();
        _finish(false, AppLocalizations.of(context)!.installTimeout, "");
      }
    });
  }

  /// 兜底：原生安装模块不可用 → 调起系统缺省安装界面（ACTION_INSTALL_PACKAGE
  /// 经 FileProvider 授权 content://）。结果由系统安装器承载，卡片提示用户
  /// 在系统界面完成；系统安装器也调不动才显示失败。
  Future<void> _handoffToSystemInstaller() async {
    final l10n = AppLocalizations.of(context)!;
    final rc = await FLauncherChannel().fallbackSystemInstall(widget.path);
    if (!mounted) return;
    if (rc == 0) {
      setState(() {
        _phase = _InstallPhase.done;
        _doneSuccess = false;
        _handedOff = true;
        _doneDetail = "";
      });
    } else {
      _finish(false, l10n.failureGeneric, l10n.installHandoffFailed);
    }
  }

  void _finish(bool success, String failureText, String detail) {
    if (!mounted) return;
    setState(() {
      _phase = _InstallPhase.done;
      _doneSuccess = success;
      _doneDetail = success
          ? detail
          : "${failureText.isEmpty ? "" : "$failureText\n"}$detail".trim();
    });
  }

  String _failureText(int status) {
    final l = AppLocalizations.of(context)!;
    // PackageInstaller 状态码：1 通用失败 2 阻止 3 取消 4 无效 5 冲突 6 存储 7 不兼容
    switch (status) {
      case 2:
        return l.failureBlocked;
      case 3:
        return l.failureAborted;
      case 4:
        return l.failureInvalid;
      case 5:
        return l.failureConflict;
      case 6:
        return l.failureStorage;
      case 7:
        return l.failureIncompatible;
      default:
        return l.failureGeneric;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 2026-12-03 用户要求：安装中/加载中阶段界面居中、紧凑——
    // 标题与内容都居中，去掉底部孤立分隔线 + 空白占位（此前下半部分
    // 空荡荡、重心偏上，看着「不正」）。确认/完成阶段保持原左对齐版式。
    final bool compact =
        _phase == _InstallPhase.installing || _phase == _InstallPhase.loading;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            width: 460,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.86,
            ),
            padding: compact
                ? const EdgeInsets.symmetric(horizontal: 32, vertical: 34)
                : const EdgeInsets.fromLTRB(32, 28, 32, 22),
            decoration: BoxDecoration(
              color: const Color(0xFF181A22).withOpacity(0.36),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x70000000),
                    blurRadius: 40,
                    offset: Offset(0, 16)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                Text(l10n.installTitle,
                    textAlign:
                        compact ? TextAlign.center : TextAlign.start,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 20, height: 1.5)),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 20, bottom: 20),
                    child: _body(l10n),
                  ),
                ),
                if (!compact) ...[
                  const Divider(height: 1, color: Colors.white12),
                  const SizedBox(height: 14),
                  _buttons(l10n),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    switch (_phase) {
      case _InstallPhase.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: CircularProgressIndicator()),
        );
      case _InstallPhase.confirm:
        return _confirmBody(l10n);
      case _InstallPhase.installing:
        // 2026-12-03 居中紧凑版式：收紧上下留白，视觉重心居中。
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(l10n.installingTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 8),
            Text(l10n.installWaitConfirm,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
          ],
        );
      case _InstallPhase.done:
        // 2026-12-04 用户要求：图标、标题、小字整体居中（外层 Column
        // 左对齐会让内容块 wrap 后靠左，需撑满宽度再居中）。
        return SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Icon(
                _handedOff
                    ? Icons.open_in_new
                    : _doneSuccess
                        ? Icons.check_circle
                        : Icons.error,
                size: 60,
                color: _handedOff
                    ? Colors.lightBlueAccent
                    : _doneSuccess
                        ? Colors.green
                        : Colors.redAccent,
              ),
              const SizedBox(height: 14),
              Text(
                _handedOff
                    ? l10n.installHandoffTitle
                    : _doneSuccess
                        ? l10n.installSuccessTitle
                        : l10n.installFailedTitle,
                style: const TextStyle(color: Colors.white, fontSize: 17),
              ),
              if (_handedOff) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.installHandoffMessage,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ] else if (_doneDetail.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _doneDetail,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        );
    }
  }

  Widget _confirmBody(AppLocalizations l10n) {
    final permissions = (_info?["permissions"] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 大图标（居中，仿系统安装器版式）
        Center(
          child: CircleAvatar(
            radius: 38,
            backgroundImage: _info?["icon"] != null
                ? FileImage(File(_info!["icon"] as String))
                : null,
            child: _info?["icon"] == null
                ? const Icon(Icons.android, size: 38, color: Colors.white54)
                : null,
          ),
        ),
        const SizedBox(height: 20),
        _row(l10n.apkLabel, (_info?["label"] as String?) ?? ""),
        _row(l10n.packageNameLabel, (_info?["packageName"] as String?) ?? ""),
        _row(l10n.versionNameLabel, (_info?["versionName"] as String?) ?? ""),
        _row(l10n.versionCodeLabel,
            (_info?["versionCode"] as num?)?.toString() ?? ""),
        _row(l10n.sizeLabel, _formatBytes(_size)),
        _row(l10n.sdkLabel,
            "${_info?["targetSdk"] ?? 0} / ${_info?["minSdk"] ?? 0}"),
        const SizedBox(height: 14),
        Text(l10n.permissionsLabel(permissions.length),
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 6),
        if (permissions.isEmpty)
          Text(l10n.noPermissions,
              style: const TextStyle(color: Colors.white38, fontSize: 12))
        else
          Container(
            constraints: const BoxConstraints(maxHeight: 190),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Scrollbar(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: permissions.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    permissions[index],
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 11.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(color: Colors.white, fontSize: 13.5)),
          ),
        ],
      ),
    );
  }

  Widget _buttons(AppLocalizations l10n) {
    switch (_phase) {
      case _InstallPhase.loading:
        return const SizedBox(height: 38);
      case _InstallPhase.confirm:
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppPillButton(
              label: l10n.cancelAction,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 14),
            AppPillButton(
              label: l10n.installAction,
              icon: Icons.download,
              primary: true,
              focusNode: _installFocus,
              onPressed: _startInstall,
            ),
          ],
        );
      case _InstallPhase.installing:
        // 安装进行中不允许取消（session 已提交，结果必达）。
        return const SizedBox(height: 38);
      case _InstallPhase.done:
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppPillButton(
              label: l10n.doneAction,
              primary: _doneSuccess,
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
    }
  }
}

String _formatBytes(int bytes) {
  if (bytes >= 1 << 30) return "${(bytes / (1 << 30)).toStringAsFixed(2)} GB";
  if (bytes >= 1 << 20) return "${(bytes / (1 << 20)).toStringAsFixed(1)} MB";
  if (bytes >= 1 << 10) return "${(bytes / (1 << 10)).toStringAsFixed(0)} KB";
  return "$bytes B";
}
