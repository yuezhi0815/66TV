import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flauncher/widgets/install/install_panel.dart';
import 'package:flauncher/widgets/settings/notifications_panel.dart';
import 'package:flauncher/providers/notifications_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/widgets/shelltv_install_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'date_time_widget.dart';
import 'network_widget.dart';
import 'weather_status_bar_widget.dart';

/// Collapsed status bar height (normal toolbar height). One single system:
/// the same icon row stays in place; focus only grows the bar (captions
/// appear under the icons) and paints a semi-transparent background.
const double kStatusBarCollapsedHeight = kToolbarHeight; // 56

/// Height of the status bar while a status-bar icon has focus: 56 + room
/// for the caption line under each icon plus comfortable vertical margins
/// (用户反馈：88 时文字被裁一半、图标贴边).
const double kStatusBarFocusedHeight = kStatusBarCollapsedHeight + 48; // 104

/// Focused-state glyph size. Focused status bar icons grow from
/// [kStatusBarIconSize] to this size with an overshoot curve (用户要求：聚焦
/// 时图标相应大些、动画明显些).
const double kStatusBarIconSizeFocused = 32;
const double kStatusBarIconSize = 24;

/// Focus indices inside the status bar, shared by the icon buttons so the
/// row can highlight whichever icon holds the focus.
// 2026-11-24 用户要求：状态栏加【直播】图标，放到最左边。
const int kIndexLive = 0;
const int kIndexInstall = 1;
const int kIndexSettings = 2;
const int kIndexNotifications = 3;
const int kIndexNetwork = 4;
const int kIndexWeather = 6;

/// 2026-11-19 用户规则：状态栏左上角显示**构建时间**，便于双方对齐「你跑的是哪版」。
// 构建命令带 --dart-define=BUILD_TAG=$(date +%m%d-%H%M) 时显示时间戳；
// 不带（正式出包 ./scripts/build_apk.sh release nots）时为空、状态栏不显示。
const String kBuildTag = String.fromEnvironment('BUILD_TAG', defaultValue: '');

class FocusAwareAppBar extends StatefulWidget implements PreferredSizeWidget {
  /// True while any status-bar icon has focus. Drives the semi-transparent
  /// background band; the bar geometry stays unchanged.
  final ValueNotifier<bool> expandedNotifier;

  /// Which status-bar icon (by index) currently holds the focus, or null.
  /// Drives the focused-icon highlight.
  final ValueNotifier<int?> focusIndexNotifier;

  const FocusAwareAppBar(
      {Key? key,
      required this.expandedNotifier,
      required this.focusIndexNotifier})
      : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return FocusAwareAppBarState();
  }

  // 动态高度：聚焦展开时向 Scaffold 申报真实高度，让 body 让位——
  // 否则 appBar 槽位固定 56dp，展开的 caption 可能被 body 覆盖裁半
  // （2026-11-16 用户反馈：聚焦时下面的字只显示一半）。
  @override
  Size get preferredSize => Size.fromHeight(
      expandedNotifier.value || focusIndexNotifier.value != null
          ? kStatusBarFocusedHeight
          : kStatusBarCollapsedHeight);
}

class FocusAwareAppBarState extends State<FocusAwareAppBar> {
  bool focused = false;
  late FocusNode _settingsFocusNode;
  late FocusNode _installFocusNode;
  late FocusNode _liveFocusNode;
  late FocusNode _notificationsFocusNode;
  late FocusNode _weatherFocusNode;

  FocusNode get settingsFocusNode => _settingsFocusNode;
  FocusNode get installFocusNode => _installFocusNode;
  FocusNode get liveFocusNode => _liveFocusNode;
  FocusNode get notificationsFocusNode => _notificationsFocusNode;
  FocusNode get weatherFocusNode => _weatherFocusNode;

  @override
  void initState() {
    super.initState();
    _settingsFocusNode = FocusNode();
    _installFocusNode = FocusNode();
    _liveFocusNode = FocusNode();
    _notificationsFocusNode = FocusNode();
    _weatherFocusNode = FocusNode();
    // Weather widget is a third-party child; track its focus for the overlay.
    _weatherFocusNode.addListener(_onWeatherFocusChange);
  }

  void _onWeatherFocusChange() =>
      _setFocusIndex(kIndexWeather, _weatherFocusNode.hasFocus);

  void _setFocusIndex(int index, bool hasFocus) {
    if (hasFocus) {
      widget.focusIndexNotifier.value = index;
    } else if (widget.focusIndexNotifier.value == index) {
      widget.focusIndexNotifier.value = null;
    }
  }

  /// 2026-11-24 用户要求：【直播】点击前检测 shelltv 安装状态，与点播海报
  /// 同款逻辑。已停用引导去设置启用；未装/版本低弹安装提示。
  Future<void> _handleLivePressed(BuildContext context) async {
    final channel = FLauncherChannel();
    final versionCode = await channel.getShelltvVersionCode();
    if (!context.mounted) return;
    if (versionCode == -2) {
      await showDialog(
        context: context,
        builder: (_) => ShelltvInstallDialog(channel: channel, disabled: true),
      );
      return;
    }
    if (versionCode < kShelltvMinVersionCode) {
      // 当贝 ROM 已装隐身对策：先直拉直播探活，能起就不打扰。
      if (versionCode < 0) {
        final launched = await channel.tryLaunchShelltvLive();
        if (launched) return;
      }
      if (!context.mounted) return;
      await showDialog(
        context: context,
        builder: (_) => ShelltvInstallDialog(
          channel: channel,
          versionTooOld: versionCode >= 0,
        ),
      );
      return;
    }
    await channel.launchTvBoxLive();
  }

  @override
  void dispose() {
    _weatherFocusNode.removeListener(_onWeatherFocusChange);
    _settingsFocusNode.dispose();
    _installFocusNode.dispose();
    _liveFocusNode.dispose();
    _notificationsFocusNode.dispose();
    _weatherFocusNode.dispose();
    super.dispose();
  }

  void focusSettings() {
    _settingsFocusNode.requestFocus();
  }

  /// Fires when focus enters/leaves the status bar subtree. Drives the
  /// background band visibility.
  void _onSubtreeFocusChange(bool hasFocus) {
    setState(() {
      focused = hasFocus;
    });
    if (widget.expandedNotifier.value != hasFocus) {
      widget.expandedNotifier.value = hasFocus;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 2026-11-16 修复：外层 Focus.onFocusChange 对后代聚焦不可靠（实测：
    // 焦点落到状态栏图标后 bar 仍保持 56dp、caption 不渲染）。展开态改由
    // expandedNotifier 与 focusIndexNotifier（每个图标自报聚焦）双信号合并
    // 驱动；外层 Focus 保留做兜底。
    final merged = Listenable.merge(
        [widget.expandedNotifier, widget.focusIndexNotifier]);
    return Focus(
      canRequestFocus: false,
      onFocusChange: _onSubtreeFocusChange,
      child: Selector<SettingsService, bool>(
        selector: (_, settings) => settings.autoHideAppBarEnabled,
        builder: (context, autoHide, child) {
          if (autoHide) {
            return AnimatedBuilder(
              animation: merged,
              builder: (context, _) => AnimatedContainer(
                  curve: Curves.decelerate,
                  duration: Duration(milliseconds: 150),
                  height: _isExpanded() ? kStatusBarCollapsedHeight : 0,
                  child: child),
            );
          }
          return child!;
        },
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: merged,
            builder: (context, _) {
              // 2026-11-16 用户要求：聚焦/失焦合成一套。同一行图标常驻，
              // 聚焦时只给整条状态栏铺半透明背景，不再用镜像放大 overlay。
              final focused = _isExpanded();
              return Container(
                color: Colors.transparent,
                child: AnimatedContainer(
                  // 用户要求：动画再明显些——加长时长 + easeOutBack 回弹。
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  height: focused ? kStatusBarFocusedHeight : kStatusBarCollapsedHeight,
                  decoration: BoxDecoration(
                    color: focused
                        ? Colors.black.withOpacity(0.45)
                        : Colors.transparent,
                  ),
                  child: AppBar(
                toolbarHeight: focused ? kStatusBarFocusedHeight : kStatusBarCollapsedHeight,
                // Line the settings glyph up with the left edge of the app tiles below
                // (sections indent 16 + 8 card margin + 8 tile inset = 32dp; the icon
                // button adds 4 padding + 2 border + 2 glyph inset, so start at 24).
                titleSpacing: 24,
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.transparent,
                // 版本对齐号（2026-11-19 用户规则）：状态栏左上角显示构建时间，
                // 大字号加粗（用户明确：不怕丑，要看得清）。正式包（无 BUILD_TAG）不显示。
                title: kBuildTag.isEmpty
                    ? const SizedBox.shrink()
                    : Text(
                        kBuildTag,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white70),
                      ),
                // 状态栏图标集中在右上角。
                actions: [
                  _iconRow(context, showCaptions: focused),
                ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  bool _isExpanded() =>
      widget.expandedNotifier.value || widget.focusIndexNotifier.value != null;

  /// The status-bar icon row. One single system: the same row is always
  /// visible; while [showCaptions] (status bar focused) each item also
  /// shows its caption under the glyph, like the reference launcher.
  Widget _iconRow(BuildContext context, {required bool showCaptions}) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 32),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 2026-11-24 用户要求：【直播】入口，放到状态栏最左边。
          // 冷启动先走 shelltv Home 初始化数据再跳直播；热启动直接直播页。
          // 与点播同款检测：未装/版本低弹安装提示，已停用弹启用引导。
          // 同日追加：【首页→直播按钮】开关控制显隐（缺省显示）。
          Selector<SettingsService, bool>(
            selector: (_, settings) => settings.showLiveButton,
            builder: (context, showLive, _) {
              if (!showLive) return const SizedBox.shrink();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _FocusableIconButton(
                    icon: Icons.live_tv_rounded,
                    focusNode: _liveFocusNode,
                    index: kIndexLive,
                    focusIndexNotifier: widget.focusIndexNotifier,
                    label: l10n.live,
                    showCaption: showCaptions,
                    onPressed: () => _handleLivePressed(context),
                  ),
                  const SizedBox(width: 16),
                ],
              );
            },
          ),
          // Install APK button (2026-11-15 用户要求：状态栏入口)
          _FocusableIconButton(
            icon: Icons.download_for_offline_outlined,
            focusNode: _installFocusNode,
            index: kIndexInstall,
            focusIndexNotifier: widget.focusIndexNotifier,
            label: l10n.installAction,
            showCaption: showCaptions,
            onPressed: () => showDialog(
                context: context, builder: (_) => const InstallPanel()),
          ),
          const SizedBox(width: 16),
          // Settings button
          _FocusableIconButton(
            icon: Icons.settings_outlined,
            focusNode: _settingsFocusNode,
            index: kIndexSettings,
            focusIndexNotifier: widget.focusIndexNotifier,
            label: l10n.settings,
            showCaption: showCaptions,
            onPressed: () => showDialog(
                context: context, builder: (_) => const SettingsPanel()),
          ),
          Selector<SettingsService, (bool, bool)>(
            selector: (_, settings) => (
              settings.showNotificationsWidgetInStatusBar,
              settings.autoHideNotificationsWidget
            ),
            builder: (context, settingsState, _) {
              final (showNotifications, autoHide) = settingsState;
              return showNotifications
                  ? Consumer<NotificationsService>(
                      builder: (context, notificationsService, _) {
                        if (notificationsService.hasPermission) {
                          final count =
                              notificationsService.notifications.length;
                          if (autoHide && count == 0) {
                            return const SizedBox.shrink();
                          }
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(width: 16),
                              _FocusableIconButton(
                                icon: count > 0
                                    ? Icons.notifications_active_outlined
                                    : Icons.notifications_outlined,
                                focusNode: _notificationsFocusNode,
                                badgeCount: count,
                                index: kIndexNotifications,
                                focusIndexNotifier: widget.focusIndexNotifier,
                                label: l10n.notifications,
                                showCaption: showCaptions,
                                onPressed: () => showDialog(
                                  context: context,
                                  builder: (_) => const NotificationsPanel(),
                                ),
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    )
                  : const SizedBox.shrink();
            },
          ),
          const SizedBox(width: 16),
          // Network indicator (conditionally shown)
          Selector<SettingsService, bool>(
            selector: (_, settings) => settings.showNetworkIndicatorInStatusBar,
            builder: (context, showNetwork, _) => showNetwork
                ? _CaptionedStatusItem(
                    label: l10n.networkIndicator,
                    showCaption: showCaptions,
                    child: NetworkWidget(
                        onFocusChange: (f) => _setFocusIndex(kIndexNetwork, f)),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 16),
          // Data usage widget
          Consumer<WeatherService>(
            builder: (context, weatherService, _) {
              return Selector<SettingsService, bool>(
                selector: (_, settings) => settings.showWeatherInStatusBar,
                builder: (context, showWeather, _) {
                  if (showWeather && weatherService.hasWeather) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 16),
                        _CaptionedStatusItem(
                          label: l10n.weather,
                          showCaption: showCaptions,
                          child: WeatherStatusBarWidget(
                              focusNode: _weatherFocusNode),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
            },
          ),
          // 2026-11-18 用户要求：恢复状态栏原有的日期/时间显示（17c5478
          // 改版时移除），由 设置→界面→状态栏 的【日期】【时间】开关控制，
          // 缺省均为关。
          Selector<SettingsService,
              ({bool showDate, bool showTime, String dateFormat, String timeFormat})>(
            selector: (context, service) => (
              showDate: service.showDateInStatusBar,
              showTime: service.showTimeInStatusBar,
              dateFormat: service.dateFormat,
              timeFormat: service.timeFormat,
            ),
            builder: (context, dt, _) {
              const textStyle = TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                shadows: [
                  Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4)
                ],
              );
              if (!dt.showDate && !dt.showTime) {
                return const SizedBox.shrink();
              }
              // 状态栏聚焦（captions 展开）时整体放大，与图标 24→32 同步。
              // 日期含中文，逐字 AnimatedSwitcher 会破坏基线对齐（中文墨迹偏低），
              // 用单 Text（animate:false）保证垂直居中。
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 1.0, end: showCaptions ? 1.3 : 1.0),
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutBack,
                builder: (context, scale, _) => Transform.scale(
                  scale: scale,
                  child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.12),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      // 垂直居中按行盒对齐：实测（语义边界）日期盒 h39 / 时间盒 h31，
                      // 基线对齐会把时间盒压低 2-3px（中心 44.5 vs 42.5），居中则两盒
                      // 同为 ~42 = 状态栏中心（2026-11-18 用户第二次截图：未聚焦时
                      // 日期和时间垂直未对齐）。之前 7px 偏移的真凶是日期多 Text
                      // AnimatedSwitcher，已改单 Text，不再需要基线 hack。
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (dt.showDate)
                          DateTimeWidget(
                            dt.dateFormat,
                            key: const Key("statusbar_date"),
                            textStyle: textStyle,
                            animate: false,
                          ),
                        if (dt.showDate && dt.showTime)
                          const SizedBox(width: 12),
                        if (dt.showTime)
                          // 视觉基线对齐：盒居中只保证盒中心重合，CJK 墨迹
                          // （实测 h30）填满 em 盒而数字墨迹（h20）上飘，时间底
                          // 比日期底高 5px（2026-11-19 screencap 实测，density1.5）。
                          // 数字下移半差 (30-20)/2px≈3.3dp 使两边墨迹底对齐。
                          Padding(
                            padding: const EdgeInsets.only(top: 3.3),
                            child: DateTimeWidget(
                              dt.timeFormat,
                              key: const Key("statusbar_clock"),
                              textStyle: textStyle.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// One status-bar item (icon button or composite widget) with a caption
/// line that fades in while the status bar is focused (captions on).
class _CaptionedStatusItem extends StatelessWidget {
  final String label;
  final bool showCaption;
  final Widget child;

  const _CaptionedStatusItem({
    required this.label,
    required this.showCaption,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      // 聚焦态图标与状态条上下沿留出 margin（用户要求）。
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: child,
      ),
    ];
    if (showCaption) {
      children.add(Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.92),
            decoration: TextDecoration.none,
            decorationColor: Colors.transparent,
            shadows: const [
              Shadow(
                  color: Colors.black54,
                  blurRadius: 6,
                  offset: Offset(0, 1))
            ],
          ),
        ),
      ));
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

/// Reusable focusable icon button with consistent outline focus indicator.
class _FocusableIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final FocusNode? focusNode;
  final int badgeCount;
  final int index;
  final ValueNotifier<int?> focusIndexNotifier;
  final String label;
  final bool showCaption;

  const _FocusableIconButton(
      {required this.icon,
      required this.onPressed,
      this.focusNode,
      this.badgeCount = 0,
      required this.index,
      required this.focusIndexNotifier,
      this.label = '',
      this.showCaption = false});

  @override
  State<_FocusableIconButton> createState() => _FocusableIconButtonState();
}

class _FocusableIconButtonState extends State<_FocusableIconButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    // 聚焦态图标 24→32dp，easeOutBack 带回弹。只跟随本项自身焦点——与网络图标
    // 同一套（用户 17:59：所有图标处理统一，栏展开不再整体变大）。
    final icon = TweenAnimationBuilder<double>(
      tween: Tween(
          begin: kStatusBarIconSize,
          end: _focused ? kStatusBarIconSizeFocused : kStatusBarIconSize),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (_, size, __) => Icon(
        widget.icon,
        size: size,
        shadows: const [
          Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2))
        ],
      ),
    );

    return _CaptionedStatusItem(
      label: widget.label,
      showCaption: widget.showCaption,
      child: Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent:
            CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed()),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) => widget.onPressed()),
      },
      child: Focus(
        focusNode: widget.focusNode,
        onFocusChange: (hasFocus) {
          setState(() => _focused = hasFocus);
          if (hasFocus) {
            widget.focusIndexNotifier.value = widget.index;
          } else if (widget.focusIndexNotifier.value == widget.index) {
            widget.focusIndexNotifier.value = null;
          }
        },
        child: InkWell(
          onTap: widget.onPressed,
          canRequestFocus: false,
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(4), // Match network indicator padding
            decoration: BoxDecoration(
              color:
                  _focused ? Colors.black.withOpacity(0.3) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              // Always reserve the border width: a BoxDecoration border adds to the
              // Container's padding, so toggling it between null and 2px would resize
              // the button and shift its siblings horizontally on every focus change.
              border: Border.all(
                color: _focused
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                width: 2,
              ),
              boxShadow: _focused
                  ? const [
                      BoxShadow(
                          color: Colors.black54, blurRadius: 8, spreadRadius: 1)
                    ]
                  : null,
            ),
            child: widget.badgeCount > 0
                ? Badge(
                    label: Text(widget.badgeCount.toString(),
                        style: const TextStyle(color: Colors.white)),
                    backgroundColor: Colors.red,
                    child: icon,
                  )
                : icon,
          ),
        ),
      ),
      ),
    );
  }
}
