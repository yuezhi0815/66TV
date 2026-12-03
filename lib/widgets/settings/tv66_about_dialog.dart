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
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flauncher/widgets/app_update_dialog.dart';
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

                  // 2026-12-03 用户要求：关闭左边加【检查更新】按钮。
                  // 点击后关闭当前对话框，走 gitee release 检查逻辑。
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppPillButton(
                        label: l10n.checkUpdateLabel,
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await _checkUpdate(context);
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

  /// 从 gitee releases（shelltv/66TV）检查最新版本，比当前新则弹升级对话框。
  Future<void> _checkUpdate(BuildContext context) async {
    try {
      debugPrint('[about66] checkUpdate: start');
      final channel = FLauncherChannel();
      final release = await channel.fetchOwnLatestRelease();
      debugPrint('[about66] checkUpdate: release=$release');
      if (!context.mounted || release == null) return;
      final url = release['url']?.toString() ?? '';
      if (url.isEmpty) return;
      final tag = release['tag']?.toString() ?? '';
      final info = await PackageInfo.fromPlatform();
      if (!context.mounted) return;
      final tagNum = int.tryParse(tag.trim());
      final bool newer;
      if (tagNum != null) {
        final code = int.tryParse(info.buildNumber);
        newer = code != null && tagNum > code;
      } else {
        final remote = parseVersionParts(tag);
        final local = parseVersionParts(info.version);
        newer = remote != null && local != null && isVersionNewer(remote, local);
      }
      if (!newer) {
        // 已是最新，提示一下。
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已是最新版本')),
        );
        return;
      }
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppUpdateDialog(
          channel: channel,
          currentVersion: info.version,
          releaseName: release['versionName']?.toString() ?? '',
          releaseTag: tag,
          notes: release['notes']?.toString() ?? '',
          url: url,
        ),
      );
    } catch (e) {
      debugPrint('[about66] checkUpdate error: $e');
    }
  }
}
