/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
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

import 'dart:async';

import 'package:flauncher/actions.dart';
import 'package:flauncher/app_image_type.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/application_info_panel.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flauncher/widgets/app_card_keys.dart';
import 'package:flauncher/providers/launcher_state.dart';
import 'package:flauncher/providers/notifications_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/app.dart';
import '../models/category.dart';

class AppCard extends StatefulWidget
{
  final App application;
  final Category category;
  final bool autofocus;
  final void Function(AxisDirection) onMove;
  final VoidCallback onMoveEnd;
  final VoidCallback? onMoveCancel;
  final int index;
  final bool handleUpNavigationToSettings;
  final bool isFirstInRow;
  final bool isLastInRow;

  /// Called when this card gains or loses focus (used to raise the focused
  /// card above its neighbours in the paint order).
  final ValueChanged<bool>? onFocusChange;

  const AppCard({
    super.key,
    required this.application,
    required this.category,
    required this.autofocus,
    required this.onMove,
    required this.onMoveEnd,
    this.onMoveCancel,
    this.index = 0,
    this.handleUpNavigationToSettings = false,
    this.isFirstInRow = false,
    this.isLastInRow = false,
    this.onFocusChange,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> with TickerProviderStateMixin {
  bool _moving = false;
  bool _clicked = false;
  DateTime? _clickedAt;
  late FocusNode _focusNode;

  // 成品缓存同步命中值：非空时首帧直接渲染图片，FutureBuilder 不闪 loading。
  (AppImageType, ImageProvider, Color?)? _syncImage;
  late Future<(AppImageType, ImageProvider, Color?)> _appImageLoadFuture;
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(
      milliseconds: 1200,
    ),
  );
  
  double _bumpDirection = 0;
  late final AnimationController _bumpController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  late final Animation<double> _bumpAnimation = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 8.0).chain(CurveTween(curve: Curves.easeOut)), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)), weight: 1),
  ]).animate(_bumpController);

  AppsService? _appsService;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();

    _appsService = Provider.of<AppsService>(context, listen: false);
    _appsService!.addListener(_onAppsServiceChanged);

    FocusManager.instance.addHighlightModeListener(_focusHighlightModeChanged);
    // 成品缓存命中 → 同步值直出；未命中 → 走加载（banner 优先/图标+主色）。
    _syncImage = _appsService!.peekAppImage(widget.application.packageName);
    _appImageLoadFuture = _syncImage != null
        ? Future.value(_syncImage)
        : _appsService!.getAppImage(widget.application.packageName);

    // Check if we need to restore focus/reorder mode after a move
    WidgetsBinding.instance.addPostFrameCallback((_) {
       if (!mounted) return;
       final appsService = Provider.of<AppsService>(context, listen: false);
       _consumePendingLaunchFocus(appsService);
       if (appsService.pendingReorderFocusPackage == widget.application.packageName &&
           appsService.pendingReorderFocusCategoryId == widget.category.id) {
          appsService.clearPendingReorderFocusPackage();
          if (!_focusNode.hasFocus) {
            _focusNode.requestFocus();
          }
          
          if (!_moving) {
            setState(() {
              _moving = true;
            });
          }
       }
    });
  }

  @override
  void didUpdateWidget(AppCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Check for pending focus on update as well
    WidgetsBinding.instance.addPostFrameCallback((_) {
       if (!mounted) return;
       final appsService = Provider.of<AppsService>(context, listen: false);
       _consumePendingLaunchFocus(appsService);
       if (appsService.pendingReorderFocusPackage == widget.application.packageName &&
           appsService.pendingReorderFocusCategoryId == widget.category.id) {
          appsService.clearPendingReorderFocusPackage();
          if (!_focusNode.hasFocus) {
            _focusNode.requestFocus();
          }
          
          if (!_moving) {
            setState(() {
              _moving = true;
            });
          }
       }
    });
  }

  @override
  void dispose() {
    if (_appsService != null) {
      _appsService!.removeListener(_onAppsServiceChanged);
    }
    FocusManager.instance.removeHighlightModeListener(_focusHighlightModeChanged);
    _animation.dispose();
    _bumpController.dispose();
    _focusNode.dispose();

    super.dispose();
  }

  void _onAppsServiceChanged() {
    // Reload the app image when the AppsService notifies of changes
    // (e.g., after setting a custom banner — the service has already
    // invalidated its finished-image cache, so peek misses and the
    // future path recomputes; unchanged apps hit the cache and skip
    // the re-decode).
    final sync = _appsService!.peekAppImage(widget.application.packageName);
    setState(() {
      _syncImage = sync;
      _appImageLoadFuture = sync != null
          ? Future.value(sync)
          : _appsService!.getAppImage(widget.application.packageName);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool showAppNames = context.select<SettingsService, bool>((s) => s.showAppNamesBelowIcons);
    final String themes = context.select<SettingsService, String>((s) => s.themes);
    final String accentColorHex = context.select<SettingsService, String>((s) => s.accentColorHex);
    final Color accentColor = Color(int.tryParse('0xFF$accentColorHex') ?? 0xFF7C4DFF);
    final bool hideHighlightOutlineOnHomescreen = context.select<SettingsService, bool>((s) => s.hideHighlightOutlineOnHomescreen);
    final bool appSelectorTransitionAnimationEnabled = context.select<SettingsService, bool>((s) => s.appSelectorTransitionAnimationEnabled);

    BorderRadius borderRadius;
    BorderRadius innerBorderRadius;

    switch (themes) {
      case 'premium':
        borderRadius = BorderRadius.circular(16);
        innerBorderRadius = BorderRadius.circular(14);
        break;
      case 'glow':
        borderRadius = BorderRadius.circular(12);
        innerBorderRadius = BorderRadius.circular(10);
        break;
      case 'squircle':
        borderRadius = BorderRadius.circular(24);
        innerBorderRadius = BorderRadius.circular(22);
        break;
      case 'classic':
        borderRadius = BorderRadius.zero;
        innerBorderRadius = BorderRadius.zero;
        break;
      case 'minimal':
        borderRadius = BorderRadius.circular(4);
        innerBorderRadius = BorderRadius.circular(2);
        break;
      case 'capsule':
        borderRadius = BorderRadius.circular(100);
        innerBorderRadius = BorderRadius.circular(98);
        break;
      case 'modern':
      default:
        borderRadius = BorderRadius.circular(16);
        innerBorderRadius = BorderRadius.circular(14);
        break;
    }

    return FocusKeyboardListener(
      onPressed: (key) => _onPressed(context, key),
      onLongPress: (key) => _onLongPress(context, key),
      builder: (context) {
        final bool shouldHighlight = _shouldHighlight(context);

        return AnimatedBuilder(
          animation: _bumpAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_bumpAnimation.value * _bumpDirection, 0),
              child: child,
            );
          },
          child: AnimatedScale(
          scale: _clicked ? 0.9 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _clicked ? 0.5 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: RepaintBoundary(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return AnimatedContainer(
                            duration: appSelectorTransitionAnimationEnabled ? const Duration(milliseconds: 260) : Duration.zero,
                            curve: Curves.easeInOutCubic,
                            transformAlignment: Alignment.center,
                            transform: _scaleTransform(context, themes, constraints.maxWidth),
                            child: Material(
                          borderRadius: borderRadius,
                          clipBehavior: Clip.antiAlias,
                          elevation: shouldHighlight ? (themes == 'minimal' ? 6 : (themes == 'classic' ? 8 : 16)) : 0,
                          shadowColor: (shouldHighlight && themes == 'glow') ? accentColor.withOpacity(0.85) : Colors.black,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Selector<NotificationsService, int>(
                                selector: (_, service) => service.getNotificationCount(widget.application.packageName),
                                builder: (context, count, _) {
                                  if (count <= 0) return const SizedBox.shrink();
                                  return Positioned(
                                    top: 8,
                                    right: 8,
                                    child: IgnorePointer(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(10),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.black45,
                                              blurRadius: 4,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        constraints: const BoxConstraints(
                                          minWidth: 20,
                                          minHeight: 20,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '$count',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              height: 1.0,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              Actions(
                                actions: <Type, Action<Intent>>{
                                  ActivateIntent: CallbackAction<ActivateIntent>(
                                    onInvoke: (_) => _onPressed(context, LogicalKeyboardKey.enter),
                                  ),
                                  ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
                                    onInvoke: (_) => _onPressed(context, LogicalKeyboardKey.enter),
                                  ),
                                },
                                child: InkWell(
                                  focusNode: _focusNode,
                                  autofocus: widget.autofocus,
                                  focusColor: Colors.transparent,
                                  child: _appImage(),
                                  onTap: () => _onPressed(context, LogicalKeyboardKey.enter),
                                  onLongPress: () => _onLongPress(context, LogicalKeyboardKey.enter),
                                  onFocusChange: (focused) {
                                    widget.onFocusChange?.call(focused);
                                    if (!focused) return;
                                    _ensureFocusVisible(context);
                                  },
                                ),
                              ),
                              if (_moving) ..._arrows(),
                              IgnorePointer(
                                child: AnimatedOpacity(
                                  duration: appSelectorTransitionAnimationEnabled ? const Duration(milliseconds: 200) : Duration.zero,
                                  curve: Curves.easeInOut,
                                  opacity: shouldHighlight ? 0 : 0.10,
                                  child: Container(color: Colors.black),
                                ),
                              ),
                              AnimatedOpacity(
                                opacity: shouldHighlight ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeInOut,
                                child: Selector<SettingsService, (bool, String)>(
                                selector: (_, settingsService) => (settingsService.appHighlightAnimationEnabled, settingsService.accentColorHex),
                                builder: (context, settings, _) {
                                  final (animationEnabled, accentColorHex) = settings;
                                  final accentColor = Color(int.parse('FF$accentColorHex', radix: 16));

                                  if (shouldHighlight && !hideHighlightOutlineOnHomescreen) {
                                    if (themes == 'premium') {
                                      _animation.stop();
                                      return const SizedBox();
                                    }
                                    if (themes == 'classic') {
                                      _animation.stop();
                                      return IgnorePointer(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius: borderRadius,
                                                border: Border.all(
                                                  color: accentColor,
                                                  width: 4
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                    if (themes == 'minimal') {
                                      _animation.stop();
                                      return IgnorePointer(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius: borderRadius,
                                                border: Border.all(
                                                  color: accentColor,
                                                  width: 2
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                    if (themes == 'glow') {
                                      _animation.stop();
                                      return IgnorePointer(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius: borderRadius,
                                                border: Border.all(
                                                  color: accentColor,
                                                  width: 3
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                    if (animationEnabled) {
                                      _animation.repeat(reverse: true);
                                      return AnimatedBuilder(
                                        animation: CurvedAnimation(parent: _animation, curve: Curves.easeInOut),
                                        builder: (context, child) {
                                          final opacity = 0.4 + (_animation.value * 0.6);

                                          return IgnorePointer(
                                            child: Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                // Outer outline (Accent Color)
                                                Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius: borderRadius,
                                                    border: Border.all(
                                                      color: accentColor.withOpacity(opacity),
                                                      width: 2
                                                    ),
                                                  ),
                                                ),
                                                // Inner outline (Black)
                                                Padding(
                                                  padding: const EdgeInsets.all(2),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      borderRadius: innerBorderRadius,
                                                      border: Border.all(
                                                        color: Colors.black.withOpacity(opacity),
                                                        width: 2
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      );
                                    } else {
                                      _animation.stop();
                                      return IgnorePointer(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius: borderRadius,
                                                border: Border.all(
                                                  color: accentColor,
                                                  width: 2
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(2),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius: innerBorderRadius,
                                                  border: Border.all(
                                                    color: Colors.black,
                                                    width: 2
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                  }

                                  _animation.stop();
                                  return const SizedBox();
                                },
                              ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (showAppNames)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      widget.application.name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
          ),
        );
      },
    );
  }


  Widget _appImage()
  {
    App app = widget.application;

    return FutureBuilder(
      future: _appImageLoadFuture,
      builder: (context, snapshot) {
        final record = _syncImage ?? snapshot.data;
        if (record != null) {

          if (record.$1 == AppImageType.Banner) {
            // Slight zoom crops the dark edges baked into many Android TV
            // banner drawables, so no black frame shows inside the card.
            return ClipRect(
              child: Transform.scale(
                scale: 1.08,
                child: Image(
                  image: record.$2,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(),
                ),
              ),
            );
          }
          else {
            // No banner: 白底卡片 + 大图标（对齐当贝桌面风格）
            final cardColor = record.$3;
            return Container(
              color: cardColor,
              padding: const EdgeInsets.all(8),
              child: Center(
                child: Image(
                  image: record.$2,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(),
                ),
              ),
            );
          }
        }
        else if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: Text(
                app.name,
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
                maxLines: 3,
              )
            ),
          );
        }
        else {
          return Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 0, width: 16),
                  Text(AppLocalizations.of(context)!.loading)
                ],
              ),
            ),
          );
        }
      }
    );
  }

  void _focusHighlightModeChanged(FocusHighlightMode mode)
  {
    setState(() { });
  }

  bool _shouldHighlight(BuildContext context)
  {
    if (!Focus.of(context).hasFocus) return false;
    // 冷启动时 highlightMode 可能因空鼠事件为 touch：见 tvPhysicalKeyPressed。
    return FocusManager.instance.highlightMode == FocusHighlightMode.traditional ||
        !tvPhysicalKeyPressed;
  }

  Matrix4 _scaleTransform(BuildContext context, String theme, double maxWidth) {
    double scale = 1.0;
    if (!_moving && _shouldHighlight(context)) {
      if (theme == 'premium') {
        scale = 1.15;
      } else if (theme == 'classic') {
        scale = 1.0;
      } else if (theme == 'minimal') {
        scale = 1.05;
      } else if (theme == 'glow' || theme == 'squircle') {
        scale = 1.12;
      } else {
        scale = 1.15;
      }

      if (maxWidth > 0) {
        // Gap between cards is at least 16px. Allow the focused card to
        // overlap its neighbours as it grows.
        double maxScale = 1.0 + (40.0 / maxWidth);
        if (scale > maxScale) {
          scale = maxScale;
        }
      }
    }
    return Matrix4.diagonal3Values(scale, scale, 1.0);
  }

  List<Widget> _arrows() {
    final arrows = <Widget>[
      _arrow(Alignment.centerLeft, Icons.keyboard_arrow_left, () {
        widget.onMove(AxisDirection.left);
      }),
      _arrow(Alignment.centerRight, Icons.keyboard_arrow_right, () {
        widget.onMove(AxisDirection.right);
      }),
    ];
    
    // Only show Up/Down arrows for grid layouts
    if (widget.category.type == CategoryType.grid) {
      arrows.add(_arrow(Alignment.topCenter, Icons.keyboard_arrow_up, () {
        widget.onMove(AxisDirection.up);
      }));
      arrows.add(_arrow(Alignment.bottomCenter, Icons.keyboard_arrow_down, () {
        widget.onMove(AxisDirection.down);
      }));
    }

    return arrows;
  }

  Widget _arrow(Alignment alignment, IconData icon, VoidCallback onTap) =>
      ExcludeFocus(
        child: Align(
          alignment: alignment,
          child: Ink(
            decoration: ShapeDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.8),
              shape: CircleBorder()
            ),
            child: SizedBox(
              height: 36,
              width: 36,
              child: IconButton(
                icon: Icon(icon, size: 24),
                onPressed: onTap,
                padding: EdgeInsets.all(0)
              )
            )
          )
        ),
      );

  DateTime? _lastMoveTime;

  /// Scrolls the enclosing scrollables so that this card is fully visible,
  /// centered when a scroll is needed. Fully visible cards do not scroll —
  /// in particular a plain page flip (top row already visible) must not
  /// trigger any scrolling.
  ///
  /// Visibility is checked against every scrollable ancestor that can
  /// actually scroll: a grid/row card's nearest "viewport" is the grid/row
  /// itself (which always reports visible), so the page scroll position must
  /// be checked separately or focus would land off-screen.
  void _ensureFocusVisible(BuildContext context) {
    final obj = context.findRenderObject();
    if (obj is! RenderBox || !obj.attached) return;

    final objRect = obj.localToGlobal(Offset.zero) & obj.size;

    var needsScroll = false;
    for (ScrollableState? scrollable = Scrollable.maybeOf(context);
         scrollable != null && !needsScroll;
         scrollable = scrollable.context.findAncestorStateOfType<ScrollableState>()) {
      final position = scrollable.position;
      if (position.maxScrollExtent - position.minScrollExtent <= 0.5) continue;
      final vpBox = scrollable.context.findRenderObject();
      if (vpBox is! RenderBox || !vpBox.attached) continue;
      final vpRect = vpBox.localToGlobal(Offset.zero) & vpBox.size;
      final fits = vpRect.left <= objRect.left + 0.5 &&
          vpRect.top <= objRect.top + 0.5 &&
          vpRect.right >= objRect.right - 0.5 &&
          vpRect.bottom >= objRect.bottom - 0.5;
      if (!fits) needsScroll = true;
    }

    if (!needsScroll) return;

    Scrollable.ensureVisible(
      context,
      alignment: 0.5,
      curve: Curves.easeInOutCubic,
      duration: const Duration(milliseconds: 250),
    );
  }

  KeyEventResult _onPressed(BuildContext context, LogicalKeyboardKey? key) {
    if (!_moving) {
      if (key == LogicalKeyboardKey.arrowLeft && widget.isFirstInRow) {
        _bumpDirection = -1.0;
        if (!_bumpController.isAnimating) {
          _bumpController.forward(from: 0.0);
        }
        return KeyEventResult.handled;
      } else if (key == LogicalKeyboardKey.arrowRight && widget.isLastInRow) {
        _bumpDirection = 1.0;
        if (!_bumpController.isAnimating) {
          _bumpController.forward(from: 0.0);
        }
        return KeyEventResult.handled;
      }
    }

    if (_moving) {
      if (AppCardKeys.isArrowKey(key)) {
        final now = DateTime.now();
        if (_lastMoveTime != null && now.difference(_lastMoveTime!) < const Duration(milliseconds: 50)) {
          return KeyEventResult.handled;
        }
        _lastMoveTime = now;
      }

      WidgetsBinding.instance.addPostFrameCallback((_) => Scrollable.ensureVisible(context,
          alignment: 0.1, duration: const Duration(milliseconds: 100), curve: Curves.easeInOut));
      if (key == LogicalKeyboardKey.arrowLeft) {
        widget.onMove(AxisDirection.left);
      } else if (key == LogicalKeyboardKey.arrowUp) {
        widget.onMove(AxisDirection.up);
      } else if (key == LogicalKeyboardKey.arrowRight) {
        widget.onMove(AxisDirection.right);
      } else if (key == LogicalKeyboardKey.arrowDown) {
        widget.onMove(AxisDirection.down);
      } else if (AppCardKeys.validationKeys.contains(key)) {
        setState(() => _moving = false);
        widget.onMoveEnd();
      } else if (AppCardKeys.cancelKeys.contains(key)) {
        setState(() => _moving = false);
        widget.onMoveCancel?.call();
        context.read<LauncherState>().suppressBackNavigation();
      } else {
        return KeyEventResult.ignored;
      }

      return KeyEventResult.handled;
    } else if (key == null || AppCardKeys.validationKeys.contains(key)) {
      // 2026-11-17 加固：复位定时器若因元素重建窗口等原因未执行，_clicked 会
      // 永久卡 true 使入口假死。带时间戳判断，残留超过 1.5s 视为失效允许重按。
      final clickedFresh = _clicked &&
          _clickedAt != null &&
          DateTime.now().difference(_clickedAt!) < const Duration(milliseconds: 1500);
      if (!clickedFresh) {
        if (_clicked) _clicked = false; // 清掉残留标志再走正常流程
        setState(() => _clicked = true);
        _clickedAt = DateTime.now();
        Future.delayed(const Duration(milliseconds: 150), () {
          if (!mounted) return;
          // 2026-11-20 记录待恢复焦点（最近使用排序返回时焦点会丢，见
          // _consumePendingLaunchFocus / CategoryRow 恢复滚动）。
          context.read<AppsService>().setPendingLaunchFocus(
              widget.application.packageName, widget.category.id);
          context.read<AppsService>().launchApp(widget.application);
          // Reset after a short delay so it looks normal when user returns
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              setState(() => _clicked = false);
              _clickedAt = null;
            }
          });
        });
      }
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowUp && widget.handleUpNavigationToSettings) {
      Actions.invoke(context, const MoveFocusToSettingsIntent());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// 2026-11-20 最近使用排序焦点恢复：进入应用后该应用被排到分类最前，原焦点
  /// 卡片滚出懒加载窗口被卸载导致焦点丢失。CategoryRow 先把目标滚回视野，
  /// 卡片（重新）构建后在此消费标记并接管焦点；onFocusChange 联动会再做
  /// ensureVisible 精调位置。
  void _consumePendingLaunchFocus(AppsService appsService) {
    if (appsService.pendingLaunchFocusPackage == widget.application.packageName &&
        appsService.pendingLaunchFocusCategoryId == widget.category.id) {
      appsService.clearPendingLaunchFocus();
      if (!_focusNode.hasFocus) {
        _focusNode.requestFocus();
      }
    }
  }

  KeyEventResult _onLongPress(BuildContext context, LogicalKeyboardKey? key) {
    if (!_moving && (key == null || AppCardKeys.longPressableKeys.contains(key))) {
      _showPanel(context);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _showPanel(BuildContext context) async {
    try {
      final result = await showDialog<ApplicationInfoPanelResult>(
        context: context,
        builder: (context) => ApplicationInfoPanel(
          category: widget.category,
          application: widget.application,
        ),
      );
      if (result == ApplicationInfoPanelResult.reorderApp) {
        setState(() => _moving = true);
      }
    } catch (e, stackTrace) {
      print('Error showing panel: $e');
      print('Stack trace: $stackTrace');
    }
  }
}
