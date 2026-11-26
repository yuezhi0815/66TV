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

import 'package:flauncher/widgets/app_card_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 冷启动焦点高亮修复（2026-11-13）：电视盒子启动过程中的空鼠/指针事件会把
/// Flutter 的 FocusManager.highlightMode 置为 touch，导致首帧已聚焦的卡片
/// 没有高亮框（按过任意实体键后模式才翻回 traditional）。在按过第一个实体键
/// 之前，AppCard 按 traditional 渲染高亮。
bool tvPhysicalKeyPressed = false;

class FocusKeyboardListener extends StatefulWidget {
  final WidgetBuilder builder;
  final KeyEventResult Function(LogicalKeyboardKey)? onPressed;
  final KeyEventResult Function(LogicalKeyboardKey)? onLongPress;

  FocusKeyboardListener({
    Key? key,
    required this.builder,
    this.onPressed,
    this.onLongPress,
  }) : super(key: key);

  @override
  _FocusKeyboardListenerState createState() => _FocusKeyboardListenerState();
}

class _FocusKeyboardListenerState extends State<FocusKeyboardListener> with WidgetsBindingObserver {
  Timer? _longPressTimer;
  bool _longPressFired = false;
  int? _keyDownAt;
  final Set<LogicalKeyboardKey> _handledKeys = {};
  // 2026-11-17 根因修复（db 盒子“点过一次后入口再点无反应”）：
  // 当贝 ROM 会丢失 key up，或用户在新应用窗口接管焦点后才松开按键，
  // 导致 _handledKeys 里的键永远无法被 key-up 清理。此后同一卡片上该键
  // 的每次按下都被当作 repeat 吞掉。方案：① 记录入集时间，超时自愈；
  // ② 应用退到后台（paused）时整集清空，此时残留的 down 状态必然已失效。
  final Map<LogicalKeyboardKey, DateTime> _handledAt = {};
  static const _handledKeyTtl = Duration(milliseconds: 1200);
  DateTime? _lastDirectionalRepeat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _longPressTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      // 退到后台/失焦：残留的 down 状态已不可能等到对应 key-up，全部作废。
      _handledKeys.clear();
      _handledAt.clear();
      _longPressTimer?.cancel();
      _keyDownAt = null;
    }
  }

  @override
  Widget build(BuildContext context) => Focus(
        canRequestFocus: false,
        onKeyEvent: (_, keyEvent) => _handleKey(context, keyEvent),
        child: Builder(builder: widget.builder),
      );

  KeyEventResult _handleKey(BuildContext context, KeyEvent keyEvent) {
    if (keyEvent is KeyRepeatEvent) {
      final key = keyEvent.logicalKey;
      if (key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.arrowRight ||
          key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.arrowDown) {
        final now = DateTime.now();
        if (_lastDirectionalRepeat != null &&
            now.difference(_lastDirectionalRepeat!) < const Duration(milliseconds: 90)) {
          return KeyEventResult.handled;
        }
        _lastDirectionalRepeat = now;

        final result = widget.onPressed?.call(key) ?? KeyEventResult.ignored;
        if (result == KeyEventResult.handled) {
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      }
    }

    switch (keyEvent.runtimeType) {
      case KeyDownEvent:
      case KeyRepeatEvent:
        return _keyDownEvent(context, keyEvent.logicalKey);
      case KeyUpEvent:
        return _keyUpEvent(context, keyEvent.logicalKey);
    }
    return KeyEventResult.handled;
  }

  KeyEventResult _keyDownEvent(BuildContext context, LogicalKeyboardKey key) {
    // Menu or info key opens options immediately without waiting
    if (AppCardKeys.menuKeys.contains(key)) {
      _longPressTimer?.cancel();
      _longPressFired = false;
      _keyDownAt = null;
      return widget.onLongPress?.call(key) ?? KeyEventResult.ignored;
    }

    if (!AppCardKeys.longPressableKeys.contains(key)) {
      final result = widget.onPressed?.call(key) ?? KeyEventResult.ignored;
      if (result == KeyEventResult.handled) {
        _handledKeys.add(key);
        _handledAt[key] = DateTime.now();
      }
      return result;
    }

    // 确定键（select/enter）：key down 时立即触发 onPressed，不等待 key up。
    // 某些 Android 9 ROM（如当贝）可能丢失或不正确分发 key up 事件，
    // 导致 key-up 触发模式在 AppCard 上无响应。用 _handledKeys 防止 repeat 重复触发。
    if (AppCardKeys.validationKeys.contains(key)) {
      if (_handledKeys.contains(key)) {
        // key repeat，已处理过，直接消费；但残留超过 TTL（key up 丢失）则自愈重按。
        final at = _handledAt[key];
        if (at != null && DateTime.now().difference(at) < _handledKeyTtl) {
          return KeyEventResult.handled;
        }
        _handledKeys.remove(key);
        _handledAt.remove(key);
      }

      // 如果之前有未清理的状态（key up 丢失），重置
      if (_keyDownAt != null) {
        _longPressTimer?.cancel();
        _keyDownAt = null;
        _longPressFired = false;
      }

      // 启动长按检测
      _keyDownAt = DateTime.now().millisecondsSinceEpoch;
      _longPressFired = false;
      _longPressTimer = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        if (_keyDownAt != null) {
          _longPressFired = true;
          _keyDownAt = null;
          widget.onLongPress?.call(key);
        }
      });

      final result = widget.onPressed?.call(key) ?? KeyEventResult.ignored;
      if (result == KeyEventResult.handled) {
        _handledKeys.add(key);
        _handledAt[key] = DateTime.now();
      }
      return result;
    }

    // 其他 longPressableKeys（如 space）：保持 key-up 触发逻辑
    if (_keyDownAt == null) {
      _keyDownAt = DateTime.now().millisecondsSinceEpoch;
      _longPressFired = false;
      _longPressTimer?.cancel();
      _longPressTimer = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        if (_keyDownAt != null) {
          _longPressFired = true;
          _keyDownAt = null;
          widget.onLongPress?.call(key);
        }
      });
      return KeyEventResult.handled;
    } else if (_longPress() && !_longPressFired) {
      _longPressTimer?.cancel();
      _longPressFired = true;
      _keyDownAt = null;
      return widget.onLongPress?.call(key) ?? KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  KeyEventResult _keyUpEvent(BuildContext context, LogicalKeyboardKey key) {
    _longPressTimer?.cancel();
    _handledAt.remove(key);
    if (_handledKeys.remove(key)) {
      return KeyEventResult.handled;
    }
    if (_longPressFired) {
      _longPressFired = false;
      return KeyEventResult.handled;
    }
    if (_keyDownAt != null) {
      _keyDownAt = null;
      return widget.onPressed?.call(key) ?? KeyEventResult.ignored;
    }
    return KeyEventResult.ignored;
  }

  bool _longPress() => _keyDownAt != null && DateTime.now().millisecondsSinceEpoch - _keyDownAt! >= 500;
}
