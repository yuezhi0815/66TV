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

import 'dart:async';
import 'dart:math';

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// 超时屏保全屏页：屏保通道图片 + 漫游时钟。任意按键/点击退出。
/// 由 FLauncher 的空闲检测在超时后推送到根 Navigator。
class ScreensaverOverlayPage extends StatefulWidget {
  const ScreensaverOverlayPage({super.key});

  @override
  State<ScreensaverOverlayPage> createState() => _ScreensaverOverlayPageState();
}

class _ScreensaverOverlayPageState extends State<ScreensaverOverlayPage> {
  Timer? _clockTimer;
  Timer? _moveTimer;
  DateTime _now = DateTime.now();
  Offset _pos = const Offset(0.5, 0.42);
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _moveTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      if (mounted) {
        setState(() {
          _pos = Offset(
            0.15 + _random.nextDouble() * 0.55,
            0.15 + _random.nextDouble() * 0.5,
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _moveTimer?.cancel();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    // 屏保画面直接复用壁纸通道：壁纸图源/换一张/自动更新只配一套，
    // 屏保跟壁纸共用同一张图及其轮播节奏。
    final ImageProvider? bg = context.read<WallpaperService>().wallpaper;
    final l10n = AppLocalizations.of(context)!;
    final weekday = [
      l10n.weekdayLong1,
      l10n.weekdayLong2,
      l10n.weekdayLong3,
      l10n.weekdayLong4,
      l10n.weekdayLong5,
      l10n.weekdayLong6,
      l10n.weekdayLong7,
    ][(_now.weekday - 1) % 7];

    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Scaffold(
          backgroundColor: Colors.black,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final cw = constraints.maxWidth;
              final ch = constraints.maxHeight;
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (bg != null)
                    Image(
                      image: bg,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  Container(color: Colors.black.withOpacity(bg != null ? 0.25 : 1.0)),
                  AnimatedPositioned(
                    duration: const Duration(seconds: 4),
                    curve: Curves.easeInOut,
                    left: _pos.dx * cw,
                    top: _pos.dy * ch,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${_two(_now.hour)}:${_two(_now.minute)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 110,
                            fontWeight: FontWeight.w200,
                            letterSpacing: 2,
                            shadows: [Shadow(blurRadius: 18, color: Colors.black54)],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.screensaverDateFormat('$weekday', '${_now.month}', '${_now.day}'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 26,
                            shadows: [Shadow(blurRadius: 10, color: Colors.black54)],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
