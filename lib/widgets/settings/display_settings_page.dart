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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'focusable_settings_tile.dart';
import 'screensaver_clock_style_page.dart';
import 'screensaver_animation_page.dart';

class DisplaySettingsPage extends StatelessWidget {
  static const String routeName = "display_settings_panel";

  const DisplaySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Column(
      children: [
        Text(localizations.displayAndScreensaver, style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                FocusableSettingsTile(
                  autofocus: true,
                  leading: const Icon(Icons.screenshot_monitor),
                  title: Text(localizations.screensaverSettings, style: Theme.of(context).textTheme.bodyMedium),
                  onPressed: () => _openScreensaverSettings(),
                ),
                FocusableSettingsTile(
                  leading: const Icon(Icons.watch_later_outlined),
                  title: Text(localizations.screensaverClockStyle, style: Theme.of(context).textTheme.bodyMedium),
                  onPressed: () => Navigator.of(context).pushNamed(ScreensaverClockStylePage.routeName),
                ),
                FocusableSettingsTile(
                  leading: const Icon(Icons.animation),
                  title: Text(localizations.screensaverAnimation, style: Theme.of(context).textTheme.bodyMedium),
                  onPressed: () => Navigator.of(context).pushNamed(ScreensaverAnimationPage.routeName),
                ),
                const _ScreensaverTimeoutSection(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openScreensaverSettings() async {
    const platform = MethodChannel('me.efesser.flauncher/method');
    platform.invokeMethod('openScreensaverSettings');
  }
}

/// 屏保超时设置（2026-11-14 用户要求：从壁纸页移入屏幕保护页）。
class _ScreensaverTimeoutSection extends StatelessWidget {
  const _ScreensaverTimeoutSection();

  static const List<int> timeoutOptions = [0, 5, 10, 30, 60];

  String _timeoutLabel(BuildContext context, int minutes) {
    final l = AppLocalizations.of(context)!;
    return minutes == 0 ? l.offLabel : l.minutesCount('$minutes');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final timeout = settings.screensaverTimeoutMinutes;
    // 焦点边框=主题色，标签与下拉框同一行（与壁纸页三个下拉框一致）。
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.timer_outlined, size: 24),
          const SizedBox(width: 8),
          Text(AppLocalizations.of(context)!.screensaverTimeoutLabel, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            child: Center(
              child: SizedBox(
                // 2026-11-18 用户要求：宽度刚好包住内容（isExpanded:false 实测
                // 仍被撑到 ~180dp，TV 字体放大下最宽项"60 分钟"+箭头+内边距≈140dp）。
                width: 140,
                child: DropdownButtonFormField<int>(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: primary, width: 2)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    isDense: true,
                  ),
                  isDense: true,
                  // 2026-11-18 用户要求：宽度包住内容即可，不要拉满。
                  isExpanded: false,
                  value: timeoutOptions.contains(timeout) ? timeout : 0,
                  onChanged: (v) {
                    if (v != null) settings.setScreensaverTimeoutMinutes(v);
                  },
                  items: timeoutOptions
                      .map((m) => DropdownMenuItem<int>(
                            value: m,
                            child: Center(child: Text(_timeoutLabel(context, m), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall)),
                          ))
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
