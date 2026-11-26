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

import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/weather_api_service.dart';
import 'package:flauncher/widgets/date_time_widget.dart';
import 'package:flauncher/widgets/weather_calendar_page.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lunar/lunar.dart';
import 'package:provider/provider.dart';

/// 构建版本标识（如 1126-1943），构建时 --dart-define=BUILD_TAG=... 注入；为空则不显示。
const String _buildTag = String.fromEnvironment('BUILD_TAG');

List<String> _weekdaysOf(AppLocalizations l) =>
    [l.weekdayShort1, l.weekdayShort2, l.weekdayShort3, l.weekdayShort4, l.weekdayShort5, l.weekdayShort6, l.weekdayShort7];

/// Home page header: large clock + date (with lunar) + weather summary.
/// Focusable: OK opens the weather & calendar detail page.
class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => HomeHeaderState();
}

class HomeHeaderState extends State<HomeHeader> {
  bool _focused = false;
  final FocusNode _focusNode = FocusNode(debugLabel: 'homeHeader');

  /// Focus entry used by the Favorites-row UP navigation (2026-11-15).
  void requestHeaderFocus() => _focusNode.requestFocus();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _openDetail() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WeatherCalendarPage()),
    );
  }

  @override
  Widget build(BuildContext context) => Selector<SettingsService, (String, String)>(
    selector: (_, service) => (
      service.timeFormat,
      service.dateFormat,
    ),
    builder: (context, formats, _) {
      final (timeFormat, dateFormat) = formats;

      return Padding(
        padding: const EdgeInsets.only(left: 16, top: 12),
        child: Actions(
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _openDetail()),
            ButtonActivateIntent:
                CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _openDetail()),
          },
          child: Focus(
            focusNode: _focusNode,
            onFocusChange: (hasFocus) => setState(() => _focused = hasFocus),
            child: GestureDetector(
              onTap: _openDetail,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: MediaQuery.of(context).size.width * 0.36,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  // 2026-11-24 用户要求：边框样式统一到系统设置（FocusableSettingsTile）。
                  // 聚焦=primary 2px；非聚焦=透明 2px 占位。
                  color: Colors.black.withOpacity(_focused ? 0.45 : 0.30),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _focused ? Theme.of(context).colorScheme.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  // 2026-11-24 用户要求：时间日期部分整体下移，上下 margin 相等。
                  // 原来是 start 对齐（左列贴顶），现改 center 让两列垂直居中。
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 7,
                      // 2026-11-24 用户要求：时间日期整体右移，使左右 margin 相等。
                      child: Padding(
                        padding: const EdgeInsets.only(left: 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _HomeClock(timeFormat: timeFormat),
                            const SizedBox(height: 6),
                            _DateLunarLine(dateFormat: dateFormat),
                            // 2026-11-26 用户要求：构建版本标识（如 1126-1943），放在日期行下方。
                            // 构建时通过 --dart-define=BUILD_TAG=1126-1943 注入；为空则不显示。
                            if (_buildTag.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                _buildTag,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.45),
                                  fontSize: 13,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      flex: 3,
                      child: _WeatherSummary(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// "11月13日" + "周五 十月初五", refreshed once a minute.
class _DateLunarLine extends StatefulWidget {
  final String dateFormat;
  const _DateLunarLine({required this.dateFormat});

  @override
  State<_DateLunarLine> createState() => _DateLunarLineState();
}

class _DateLunarLineState extends State<_DateLunarLine> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final lunar = Solar.fromDate(now).getLunar();
    final lunarText = l.lunarDateLabel(lunar.getMonthInChinese(), lunar.getDayInChinese());
    final textShadows = const [
      Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 10),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.dateMonthDayFormat('${now.month}', '${now.day}'),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w400,
            color: Colors.white.withOpacity(0.95),
            shadows: textShadows,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${_weekdaysOf(l)[now.weekday - 1]}  $lunarText',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w400,
            color: Colors.white.withOpacity(0.95),
            shadows: textShadows,
          ),
        ),
      ],
    );
  }
}

/// Big clock for the home page. Uses a plain (non-animated) text: the
/// per-character animation is too expensive at this size and can mis-measure
/// inside the home header's unbounded row.
class _HomeClock extends StatelessWidget {
  final String timeFormat;

  const _HomeClock({required this.timeFormat});

  @override
  Widget build(BuildContext context) {
    final hasAmPm = timeFormat.contains('a');
    final timeOnlyRaw = hasAmPm
        ? timeFormat.replaceAll(RegExp(r'\s*a\s*'), '').trim()
        : timeFormat;
    // 严格按设计稿显示："09 : 07"，冒号两侧留白。
    final timeOnly = timeOnlyRaw.replaceAll(':', ' : ');

    final timeStyle = TextStyle(
      fontSize: 64,
      fontWeight: FontWeight.w400,
      letterSpacing: 4.0,
      color: Colors.white.withOpacity(0.95),
      shadows: const [Shadow(color: Colors.black54, offset: Offset(2, 2), blurRadius: 16)],
    );

    if (!hasAmPm) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: DateTimeWidget(timeOnly, animate: false, textStyle: timeStyle),
      );
    }

    final amPmStyle = timeStyle.copyWith(
      fontSize: 42,
      fontWeight: FontWeight.w400,
      letterSpacing: 1.0,
    );

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DateTimeWidget(timeOnly, animate: false, textStyle: timeStyle),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              DateTimeWidget('a', animate: false, textStyle: amPmStyle),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

/// Weather icon + city + temperature range, from the Open-Meteo backed
/// WeatherApiService.
class _WeatherSummary extends StatelessWidget {
  const _WeatherSummary();

  @override
  Widget build(BuildContext context) => Consumer2<WeatherApiService, SettingsService>(
    builder: (context, weatherApi, settings, _) {
      final now = weatherApi.now;
      final textShadows = const [
        Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 10)
      ];

      final Widget icon = now != null
          ? Text(
              weatherCodeIcon(now.code),
              style: TextStyle(
                fontSize: 80,
                color: Colors.amber,
                shadows: const [Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 8)],
              ),
            )
          : const SizedBox(height: 80);

      final Widget range = now != null
          ? Text(
              '${(now.minTemp ?? 0).round()}°~${(now.maxTemp ?? 0).round()}°',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w400,
                color: Colors.white.withOpacity(0.95),
                shadows: textShadows,
              ),
            )
          : const SizedBox(height: 26);

      return Column(
        // 严格按设计稿：太阳图标、城市、温度三者居中对齐为一组。
        crossAxisAlignment: CrossAxisAlignment.center,
        // 2026-11-23 用户要求修复：关闭热播推荐时天气卡被拉高。根因=
        // mainAxisSize 默认 max 会让本列在松约束（时钟卡位于
        // Flexible(loose) 内）下填满可用高度 → 时钟卡被撑到 flex 区全高。
        // min = 按内容高度，热播行的 IntrinsicHeight stretch 场景为紧约束，
        // 不受影响。
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(height: 16),
          Text(
            settings.weatherCity,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w400,
              color: Colors.white.withOpacity(0.95),
              shadows: textShadows,
            ),
          ),
          const SizedBox(height: 8),
          range,
        ],
      );
    },
  );
}
