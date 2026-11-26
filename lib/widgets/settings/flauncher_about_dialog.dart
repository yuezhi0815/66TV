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

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flauncher/widgets/settings/donate_dialog.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/providers/settings_service.dart';

class LTvLauncherAboutDialog extends StatelessWidget {
  const LTvLauncherAboutDialog({Key? key}) : super(key: key);

  /// 2026-11-19 用户要求:版本信息固化,不再随构建自动变化,发版时手动改这里。
  static const String pinnedVersionLabel = "v2026.11.19";

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accentColor = Theme.of(context).colorScheme.primary;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      // 2026-11-24 用户要求：壳统一到 app_prompts 玻璃模板；
      // 中间链接按钮保留原风格（焦点颜色换主题色），底部关闭走 AppPillButton。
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
                  // App Icon
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      "assets/icon.png",
                      height: 56,
                      width: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Title & Version
                  const Text(
                    "LTvLauncher",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    pinnedVersionLabel,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.developedByLabel,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Description
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.aboutAppDescription,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Community Links
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.communityLinksLabel,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Link buttons — 原风格，焦点颜色统一主题色
                  _LinkButton(
                    icon: Icons.language,
                    iconColor: const Color(0xFF7C4DFF),
                    label: l10n.websiteLabel,
                    accentColor: accentColor,
                    autofocus: true,
                    onPressed: () => FLauncherChannel()
                        .openUrl("https://leanbitlab.github.io/LeanBitLab/"),
                  ),
                  const SizedBox(height: 6),
                  _LinkButton(
                    icon: Icons.code,
                    iconColor: Colors.white70,
                    label: l10n.githubRepositoryLabel,
                    accentColor: accentColor,
                    onPressed: () => FLauncherChannel()
                        .openUrl("https://github.com/leanbitlab-org/LtvLauncher"),
                  ),
                  const SizedBox(height: 6),
                  _LinkButton(
                    icon: Icons.send_rounded,
                    iconColor: const Color(0xFF2CA5E0),
                    label: "Telegram (@LeanBitLab)",
                    accentColor: accentColor,
                    onPressed: () =>
                        FLauncherChannel().openUrl("https://t.me/LeanBitLab"),
                  ),
                  const SizedBox(height: 6),
                  _LinkButton(
                    icon: Icons.forum_rounded,
                    iconColor: const Color(0xFFFF4500),
                    label: "Reddit (r/LeanBitLab_)",
                    accentColor: accentColor,
                    onPressed: () => FLauncherChannel()
                        .openUrl("https://www.reddit.com/r/LeanBitLab_/"),
                  ),
                  const SizedBox(height: 6),
                  _LinkButton(
                    icon: Icons.favorite_rounded,
                    iconColor: const Color(0xFFE91E63),
                    label: l10n.supportAndDonate,
                    accentColor: accentColor,
                    onPressed: () {
                      Navigator.of(context).pop();
                      showDialog(
                        context: context,
                        builder: (_) => const DonateDialog(),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Close — 模板统一风格 AppPillButton
                  AppPillButton(
                    label: l10n.closeLabel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 链接按钮——原风格（圆角矩形+图标+文字），
/// 2026-11-24 用户要求：焦点颜色统一为主题色（accentColor）。
class _LinkButton extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color accentColor;
  final VoidCallback onPressed;
  final bool autofocus;

  const _LinkButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.accentColor,
    required this.onPressed,
    this.autofocus = false,
  });

  @override
  State<_LinkButton> createState() => _LinkButtonState();
}

class _LinkButtonState extends State<_LinkButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed()),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => widget.onPressed()),
      },
      child: Focus(
        autofocus: widget.autofocus,
        onFocusChange: (hasFocus) => setState(() => _focused = hasFocus),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _focused ? widget.accentColor.withOpacity(0.2) : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                // 2026-11-24：焦点颜色从白色统一为主题色
                color: _focused ? widget.accentColor : Colors.transparent,
                width: _focused ? 2 : 0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 16, color: _focused ? Colors.white : widget.iconColor),
                const SizedBox(width: 8),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: _focused ? FontWeight.bold : FontWeight.w500,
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
