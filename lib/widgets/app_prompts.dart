/*
 * 统一提示框模板（2026-11-23 用户定稿，作为后续所有提示的基准）：
 *   1. AppConfirmDialog / showAppConfirmDialog —— 有按钮需确认的对话弹窗
 *      （雾面玻璃底：半透明 + 背景虚化 + 白 15% 描边，标题 19）；
 *   2. AppPillButton —— 胶囊按钮；焦点框与【主题】设置一致：
 *      colorScheme.primary 2px 边（settings FocusableSettingsTile 口径），
 *      聚焦主按钮 primary/30 底、次按钮 primary/14 底，文字聚焦转白；
 *   3. AppToast.show —— 纯提示 toast（底部升起，同玻璃家族，
 *      参照壁纸设置成功提示的用法，3 秒自动消失）。
 */

import 'dart:ui';

import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// 2026-11-23 用户要求：按钮圆角与【主题】形状设置统一（映射同 app_card）。
BorderRadius appButtonRadius(String themes) {
  switch (themes) {
    case 'glow':
      return BorderRadius.circular(12);
    case 'squircle':
      return BorderRadius.circular(24);
    case 'classic':
      return BorderRadius.zero;
    case 'minimal':
      return BorderRadius.circular(4);
    case 'capsule':
      return BorderRadius.circular(999);
    case 'premium':
    case 'modern':
    default:
      return BorderRadius.circular(16);
  }
}

// ==================== 胶囊按钮 ====================

class AppPillButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;

  /// 可选前置小图标（2026-11-24 安装卡片「安装」按钮带下载图标）。
  final IconData? icon;

  /// 可选外部 FocusNode（2026-11-24 安装卡片用：dialog 弹出后
  /// autofocus 在 TV ROM 上可能被主页 grid 夺走，需显式 requestFocus）。
  final FocusNode? focusNode;

  /// true = 主按钮（安装/确认），文字未聚焦时用主题色。
  final bool primary;
  final bool autofocus;

  const AppPillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.focusNode,
    this.primary = false,
    this.autofocus = false,
  });

  @override
  State<AppPillButton> createState() => _AppPillButtonState();
}

class _AppPillButtonState extends State<AppPillButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    // 2026-11-23 用户要求：焦点框样式与【主题】设置一致（primary 2px）；
    // 圆角跟随【主题】形状设置（appButtonRadius，同 app_card 映射）。
    final primary = Theme.of(context).colorScheme.primary;
    final themes = context.select<SettingsService, String>((s) => s.themes);
    final radius = appButtonRadius(themes);
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
          widget.onPressed?.call();
          return null;
        }),
        ButtonActivateIntent:
            CallbackAction<ButtonActivateIntent>(onInvoke: (_) {
          widget.onPressed?.call();
          return null;
        }),
      },
      child: Focus(
        focusNode: widget.focusNode,
        autofocus: widget.focusNode == null && widget.autofocus,
        onFocusChange: (hasFocus) => setState(() => _focused = hasFocus),
        child: GestureDetector(
          onTap: widget.onPressed,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            // 2026-11-24 用户要求：按钮整体缩小，比中间文字内容略大。
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: !_focused
                  ? Colors.transparent
                  : primary.withOpacity(widget.primary ? 0.30 : 0.14),
              border: Border.all(
                color: _focused ? primary : Colors.white.withOpacity(0.22),
                width: _focused ? 2 : 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    size: 15,
                    color: _focused
                        ? Colors.white
                        : widget.primary
                            ? primary
                            : Colors.white54,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 13,
                    color: _focused
                        ? Colors.white
                        : widget.primary
                            ? primary
                            : Colors.white54,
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

// ==================== 确认弹窗 ====================

/// 雾面玻璃确认弹窗（内容区自定，按钮走 [AppPillButton]）。
class AppConfirmDialog extends StatelessWidget {
  static const double kWidth = 380;

  final String title;
  final Widget? body;
  final List<Widget> actions;

  const AppConfirmDialog({
    super.key,
    required this.title,
    this.body,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            width: kWidth,
            padding: const EdgeInsets.fromLTRB(30, 30, 30, 24),
            decoration: BoxDecoration(
              // 2026-11-23 用户指正：玻璃透明度再高一些（0.52 → 0.36）。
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 19, height: 1.55)),
                if (body != null) ...[
                  const SizedBox(height: 18),
                  body!,
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 14),
                      actions[i],
                    ],
                  ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 便捷入口：按钮描述 (label, primary, autofocus)。
Future<T?> showAppConfirmDialog<T>(
  BuildContext context, {
  required String title,
  Widget? body,
  required List<
          ({
            String label,
            bool primary,
            bool autofocus,
            VoidCallback? onPressed
          })>
      buttons,
}) =>
    showDialog<T>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: title,
        body: body,
        actions: [
          for (final b in buttons)
            AppPillButton(
              label: b.label,
              primary: b.primary,
              autofocus: b.autofocus,
              onPressed: b.onPressed ?? () => Navigator.of(context).pop(),
            ),
        ],
      ),
    );

// ==================== Toast ====================

/// 纯提示 toast（2026-11-23 用户定稿：与确认弹窗同玻璃家族，
/// 贴底升起、3 秒自动消失，参照壁纸设置成功提示的用法）。
class AppToast {
  /// 构造玻璃条 SnackBar（show 之外供「先取 messenger 再关弹窗」的场景）。
  static SnackBar build(
    String text, {
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) =>
      SnackBar(
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                decoration: BoxDecoration(
                  color: const Color(0xFF181A22).withOpacity(0.60),
                  border: Border.all(color: Colors.white.withOpacity(0.13)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white, size: 18),
                      const SizedBox(width: 9),
                    ],
                    Flexible(
                      child: Text(text,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  static void show(
    BuildContext context, {
    required String text,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.showSnackBar(build(text, icon: icon, duration: duration));
  }
}
