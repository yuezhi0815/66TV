/*
 * Weather & calendar detail page: today's weather + 4-day forecast +
 * Chinese lunar almanac (yi/ji) + monthly calendar with lunar dates.
 * Data: Open-Meteo (no key); lunar: local `lunar` package.
 */

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/weather_api_service.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:lunar/lunar.dart';
import 'package:provider/provider.dart';

List<String> _weekdayHeadersOf(AppLocalizations l) => [
      l.calendarWeekday1,
      l.calendarWeekday2,
      l.calendarWeekday3,
      l.calendarWeekday4,
      l.calendarWeekday5,
      l.calendarWeekday6,
      l.calendarWeekday7
    ];

class WeatherCalendarPage extends StatelessWidget {
  const WeatherCalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B2622), Color(0xFF123B33)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(flex: 5, child: _LeftColumn()),
                const SizedBox(width: 32),
                const Expanded(flex: 6, child: _CalendarGrid()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LeftColumn extends StatelessWidget {
  const _LeftColumn();

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherApiService>(
      builder: (context, weatherApi, _) {
        final now = weatherApi.now;
        final days = weatherApi.daily;

        final List<Widget> children = [
          _TodayCard(now: now, loading: weatherApi.loading),
          const SizedBox(height: 14),
          _ForecastRow(days: days),
          const SizedBox(height: 14),
          const _LunarAlmanacCard(),
          const SizedBox(height: 14),
          FocusableSettingsTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(
              AppLocalizations.of(context)!
                  .cityCurrent(context.read<SettingsService>().weatherCity),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            onPressed: () => _editCity(context),
          ),
          if (weatherApi.failed || weatherApi.now == null)
            FocusableSettingsTile(
              leading: const Icon(Icons.refresh),
              title: Text(AppLocalizations.of(context)!.refreshWeatherLabel,
                  style: const TextStyle(fontSize: 14)),
              onPressed: () => context.read<WeatherApiService>().refresh(),
            ),
        ];

        return ListView(children: children);
      },
    );
  }

  Future<void> _editCity(BuildContext context) async {
    final settings = context.read<SettingsService>();
    final controller = TextEditingController(text: settings.weatherCity);
    final result = await showDialog<String>(
      context: context,
      // 2026-11-23 用户要求：所有对话框采用统一标准模板（app_prompts.dart）。
      builder: (dialogContext) => AppConfirmDialog(
        title: AppLocalizations.of(context)!.cityDialogTitle,
        body: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.cityInputHint),
          onSubmitted: (v) => Navigator.of(dialogContext).pop(v),
        ),
        actions: [
          AppPillButton(
            label: AppLocalizations.of(context)!.cancel,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          AppPillButton(
            label: AppLocalizations.of(context)!.ok,
            primary: true,
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty && context.mounted) {
      await context.read<SettingsService>().setWeatherCity(result);
      await context.read<WeatherApiService>().onCityChanged();
    }
  }
}

class _TodayCard extends StatelessWidget {
  final WeatherNow? now;
  final bool loading;

  const _TodayCard({required this.now, required this.loading});

  @override
  Widget build(BuildContext context) {
    final city = context.watch<SettingsService>().weatherCity;
    final l = AppLocalizations.of(context)!;
    final aqi = now?.aqi;
    final aqiLabel = aqi != null ? aqiCategory(l, aqi) : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4FC3F7), Color(0xFF1976D2)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(AppLocalizations.of(context)!.todayWeatherLabel,
                  style: TextStyle(
                      fontSize: 15, color: Colors.white.withOpacity(0.9))),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.place, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(city,
                        style:
                            const TextStyle(fontSize: 13, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                now != null ? '${now!.temp.round()}°' : (loading ? '--' : '--'),
                style: const TextStyle(
                  fontSize: 84,
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (now != null)
                          Text(weatherCodeIcon(now!.code),
                              style:
                                  TextStyle(fontSize: 32, color: Colors.amber)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            now != null
                                ? AppLocalizations.of(context)!.todayCondition(
                                    weatherCodeText(
                                        AppLocalizations.of(context)!,
                                        now!.code))
                                : AppLocalizations.of(context)!.noDataLabel,
                            style: const TextStyle(
                                fontSize: 15, color: Colors.white),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (now != null)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          Text(
                            '${(now!.minTemp ?? 0).round()}°/${(now!.maxTemp ?? 0).round()}°',
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.95)),
                          ),
                          if (aqiLabel != null) ...[
                            Text(AppLocalizations.of(context)!.airQualityLabel,
                                style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.9))),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(aqiLabel,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.white)),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ForecastRow extends StatelessWidget {
  final List<DayForecast> days;
  const _ForecastRow({required this.days});

  @override
  Widget build(BuildContext context) {
    final shown = days.take(4).toList();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 44,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: Colors.white24,
              ),
            Expanded(child: _ForecastCell(day: shown[i], isToday: i == 0)),
          ],
        ],
      ),
    );
  }
}

class _ForecastCell extends StatelessWidget {
  final DayForecast day;
  final bool isToday;

  const _ForecastCell({required this.day, required this.isToday});

  @override
  Widget build(BuildContext context) {
    final weekday = [
      AppLocalizations.of(context)!.weekdayShort1,
      AppLocalizations.of(context)!.weekdayShort2,
      AppLocalizations.of(context)!.weekdayShort3,
      AppLocalizations.of(context)!.weekdayShort4,
      AppLocalizations.of(context)!.weekdayShort5,
      AppLocalizations.of(context)!.weekdayShort6,
      AppLocalizations.of(context)!.weekdayShort7,
    ][day.date.weekday - 1];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(weatherCodeIcon(day.code),
            style: TextStyle(fontSize: 34, color: Colors.amber)),
        const SizedBox(height: 4),
        Text(
          '${day.minTemp.round()}°',
          style: const TextStyle(fontSize: 17, color: Colors.white),
        ),
        Text(
          '${day.maxTemp.round()}°',
          style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.6)),
        ),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context)!.weekdayCondition(weekday,
              weatherCodeText(AppLocalizations.of(context)!, day.code)),
          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.75)),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _LunarAlmanacCard extends StatelessWidget {
  const _LunarAlmanacCard();

  @override
  Widget build(BuildContext context) {
    final solar = Solar.fromDate(DateTime.now());
    final lunar = solar.getLunar();
    final yi = lunar.getDayYi().take(8).toList();
    final ji = lunar.getDayJi().take(8).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.lunarDateLabel(
                lunar.getMonthInChinese(), lunar.getDayInChinese()),
            style: const TextStyle(
                fontSize: 23, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            AppLocalizations.of(context)!.wuxingChongshaLabel(
                lunar.getDayNaYin(),
                lunar.getDayChongDesc(),
                lunar.getDaySha()),
            style:
                TextStyle(fontSize: 18, color: Colors.white.withOpacity(0.7)),
          ),
          const SizedBox(height: 12),
          _YiJiRow(
              label: AppLocalizations.of(context)!.yiLabel,
              color: const Color(0xFF43A047),
              items: yi),
          const SizedBox(height: 8),
          _YiJiRow(
              label: AppLocalizations.of(context)!.jiLabel,
              color: const Color(0xFFE53935),
              items: ji),
        ],
      ),
    );
  }
}

class _YiJiRow extends StatelessWidget {
  final String label;
  final Color color;
  final List<String> items;

  const _YiJiRow(
      {required this.label, required this.color, required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Text(label,
              style: const TextStyle(fontSize: 15, color: Colors.white)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            items.isEmpty ? '—' : items.join('  '),
            style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.9),
                height: 1.6),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Monthly calendar with lunar day names, festivals (red) and solar terms.
class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid();

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final year = today.year;
    final month = today.month;
    final monthStart = DateTime(year, month, 1);
    final offset = monthStart.weekday - 1; // Monday-first
    final gridStart = monthStart.subtract(Duration(days: offset));
    final rows = <Widget>[];
    for (var r = 0; r < 6; r++) {
      final cells = <Widget>[];
      for (var c = 0; c < 7; c++) {
        final date = gridStart.add(Duration(days: r * 7 + c));
        cells.add(
            Expanded(child: _DayCell(date: date, month: month, today: today)));
      }
      rows.add(Expanded(child: Row(children: cells)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Spacer(),
            Text(
                AppLocalizations.of(context)!
                    .yearMonthFormat('$year', '$month'),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final w in _weekdayHeadersOf(AppLocalizations.of(context)!))
              Expanded(
                child: Center(
                  child: Text(w,
                      style: TextStyle(
                          fontSize: 14, color: Colors.white.withOpacity(0.6))),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final int month;
  final DateTime today;

  const _DayCell(
      {required this.date, required this.month, required this.today});

  @override
  Widget build(BuildContext context) {
    final inMonth = date.month == month;
    final isToday = date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
    final lunar = Solar.fromDate(date).getLunar();

    final festivals = <String>[
      ...lunar.getFestivals(),
      ...lunar.getOtherFestivals(),
    ];
    final jieqi = lunar.getJieQi();
    String lunarLine;
    bool highlighted = false;
    if (jieqi.isNotEmpty) {
      lunarLine = jieqi;
      highlighted = true;
    } else if (festivals.isNotEmpty) {
      lunarLine = festivals.first;
      highlighted = true;
    } else {
      final dayCn = lunar.getDayInChinese();
      lunarLine = dayCn == '初一' ? '${lunar.getMonthInChinese()}月' : dayCn;
    }

    final dayNumber = Text(
      '${date.day}',
      style: TextStyle(
        fontSize: 18,
        fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
        color: inMonth
            ? (isToday ? Colors.white : Colors.white.withOpacity(0.92))
            : Colors.white.withOpacity(0.35),
      ),
    );

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border:
                  isToday ? Border.all(color: Colors.white, width: 1.6) : null,
            ),
            child: inMonth ? dayNumber : const SizedBox(height: 38),
          ),
          const SizedBox(height: 2),
          Text(
            lunarLine,
            style: TextStyle(
              fontSize: 10.5,
              color: highlighted
                  ? const Color(0xFFFF8A80)
                  : (inMonth
                      ? Colors.white.withOpacity(0.55)
                      : Colors.white.withOpacity(0.3)),
            ),
          ),
        ],
      ),
    );
  }
}
