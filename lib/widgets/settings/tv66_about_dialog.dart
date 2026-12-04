/*
 * FLauncher
 * Copyright (C) 2024 LeanBitLab
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'dart:ui';

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/services/app_update_service.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flauncher/widgets/app_update_dialog.dart';
import 'package:flauncher/widgets/settings/wallpaper_source_widgets.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// 2026-11-19 用户要求:【关于LTvLauncher】下方新增【关于66TV】,
/// 界面与关于LTvLauncher类似,名称与图标改为66TV,描述为二次开发特色说明。
class TV66AboutDialog extends StatelessWidget {
  final PackageInfo packageInfo;

  const TV66AboutDialog({
    Key? key,
    required this.packageInfo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // 2026-11-24 用户要求：按钮统一到 AppPillButton（app_prompts 模板），
    // 形状/焦点颜色随【主题】设置走。
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            width: 380,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.88,
            ),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF181A22).withOpacity(0.36),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x70000000),
                    blurRadius: 40,
                    offset: Offset(0, 16)),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 2026-12-03 用户要求：图标与文字块水平排列，
                  // 66TV 和 v1.0 (10) 保持上下关系。
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 66TV Icon
                      Container(
                        height: 56,
                        width: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFF193662),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Image.asset(
                          "assets/ic_launcher_foreground_66tv.png",
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 14),
                      // 66TV + version
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "66TV",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "v${packageInfo.version} (${packageInfo.buildNumber})",
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Description
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.about66tvDescription,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2026-12-04 用户要求：加「Gitee 仓库（使用说明）」长按钮，
                  // 样式同【关于LTvLauncher】的 _LinkButton，跳转仓库主页。
                  _GiteeLinkButton(
                    accentColor: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 14),

                  // 2026-12-03 用户要求：关闭左边加【检查更新】按钮。
                  // 点击后关闭当前对话框，走 gitee release 检查逻辑。
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppPillButton(
                        label: l10n.checkUpdateLabel,
                        onPressed: () async {
                          // 2026-12-03 修复：先在 pop 前存下祖先 state（Navigator /
                          // ScaffoldMessenger 不随本 dialog 销毁），pop 后再用它们
                          // 弹窗/提示——否则传进去的 context 已 unmounted，
                          // 检查完什么都不显示（用户反馈「检查更新没提示」）。
                          final navigator = Navigator.of(context);
                          final messenger = ScaffoldMessenger.of(context);
                          navigator.pop();
                          await _checkUpdate(navigator, messenger);
                        },
                      ),
                      const SizedBox(width: 12),
                      AppPillButton(
                        label: l10n.closeLabel,
                        autofocus: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 从 version.json 检查最新版本，比当前新则弹升级对话框。
  /// 传 NavigatorState / ScaffoldMessengerState 而非 dialog 的 context——
  /// 本 dialog 在调用前已 pop，其 context 已 unmounted，用它会静默失败。
  Future<void> _checkUpdate(
    NavigatorState navigator,
    ScaffoldMessengerState messenger,
  ) async {
    try {
      debugPrint('[about66] checkUpdate: start');
      final result = await AppUpdateService.check();
      debugPrint('[about66] checkUpdate: result=${result?.release}');
      if (result == null) {
        // 2026-12-03 用户要求：复用壁纸提示条（imageSnackBar，贴底全宽），
        // 不用 AppToast 小气泡。
        messenger.showSnackBar(imageSnackBar(
          content: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.redAccent),
              SizedBox(width: 8),
              Text('检查更新失败，请稍后重试'),
            ],
          ),
        ));
        return;
      }
      final release = result.release;
      final info = result.localInfo;
      if (!result.hasUpdate) {
        messenger.showSnackBar(imageSnackBar(
          content: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline, color: Colors.lightGreenAccent),
              SizedBox(width: 8),
              Text('已是最新版本'),
            ],
          ),
        ));
        return;
      }
      // navigator.context 一直存活（Navigator 是祖先，不随本 dialog 销毁），
      // 用它 showDialog 才能正确套 Dialog 样式且不被 unmounted context 吞掉。
      await showDialog(
        context: navigator.context,
        barrierDismissible: false,
        builder: (_) => AppUpdateDialog(
          channel: FLauncherChannel(),
          currentVersion: info.version,
          releaseName: release['versionName']?.toString() ?? '',
          notes: release['notes']?.toString() ?? '',
          url: release['url']?.toString() ?? '',
        ),
      );
    } catch (e) {
      debugPrint('[about66] checkUpdate error: $e');
      messenger.showSnackBar(imageSnackBar(
        content: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('检查更新失败，请稍后重试'),
          ],
        ),
      ));
    }
  }
}

/// 2026-12-04：「Gitee 仓库（使用说明）」长按钮，样式复用
/// 【关于LTvLauncher】的 _LinkButton（同款焦点态），跳转 Gitee 仓库主页。
class _GiteeLinkButton extends StatefulWidget {
  final Color accentColor;

  const _GiteeLinkButton({required this.accentColor});

  @override
  State<_GiteeLinkButton> createState() => _GiteeLinkButtonState();
}

class _GiteeLinkButtonState extends State<_GiteeLinkButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    const url = "https://gitee.com/shelltv/66TV";
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => FLauncherChannel().openUrl(url)),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) => FLauncherChannel().openUrl(url)),
      },
      child: Focus(
        onFocusChange: (hasFocus) => setState(() => _focused = hasFocus),
        child: GestureDetector(
          onTap: () => FLauncherChannel().openUrl(url),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _focused
                  ? widget.accentColor.withOpacity(0.2)
                  : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _focused ? widget.accentColor : Colors.transparent,
                width: _focused ? 2 : 0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.code,
                    size: 16,
                    color: _focused ? Colors.white : Colors.white70),
                const SizedBox(width: 8),
                const Text(
                  "Gitee 仓库（使用说明）",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
