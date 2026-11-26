/*
 * FLauncher
 * Copyright (C) 2024 Oscar Rojas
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

import 'package:flauncher/widgets/rounded_switch_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';

import '../../providers/settings_service.dart';

class StatusBarPanelPage extends StatelessWidget {
  static const String routeName = "status_bar_panel";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;
    SettingsService settingsService = Provider.of(context);

    return Column(
        children: [
          Text(localizations.statusBar, style: Theme.of(context).textTheme.titleLarge),
          Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                RoundedSwitchListTile(
                  autofocus: true,
                  compact: true,
                  value: settingsService.autoHideAppBarEnabled,
                  onChanged: (value) => settingsService.setAutoHideAppBarEnabled(value),
                  title: Text(localizations.autoHideAppBar, style: Theme.of(context).textTheme.bodyMedium),
                  secondary: Icon(Icons.visibility_off_outlined),
                ),
                // 2026-11-23 用户要求：去掉【自动隐藏状态栏】下的分隔线。
                // 2026-11-23 用户要求：新增【热播推荐】开关，控制首页豆瓣
                // 热播海报行是否显示（缺省为是）。
                RoundedSwitchListTile(
                  compact: true,
                  value: settingsService.showHotRecommendations,
                  onChanged: (value) => settingsService.setShowHotRecommendations(value),
                  title: Text(localizations.hotRecommendations, style: Theme.of(context).textTheme.bodyMedium),
                  secondary: Icon(Icons.local_fire_department_outlined),
                ),
                // 2026-11-24 用户要求：【热播推荐】下加【直播按钮】开关，
                // 控制状态栏直播入口显隐（缺省为显示）。
                RoundedSwitchListTile(
                  compact: true,
                  value: settingsService.showLiveButton,
                  onChanged: (value) => settingsService.setShowLiveButton(value),
                  title: Text(localizations.liveButton, style: Theme.of(context).textTheme.bodyMedium),
                  secondary: Icon(Icons.live_tv_outlined),
                ),
                RoundedSwitchListTile(
                  compact: true,
                  value: settingsService.showDateInStatusBar,
                  onChanged: (value) => settingsService.setShowDateInStatusBar(value),
                  title: Text(localizations.date),
                  secondary: Icon(Icons.calendar_today_outlined)
                ),
                RoundedSwitchListTile(
                  compact: true,
                  value: settingsService.showTimeInStatusBar,
                  onChanged: (value) => settingsService.setShowTimeInStatusBar(value),
                  title: Text(localizations.time),
                  secondary: Icon(Icons.watch_later_outlined)
                ),
                // 2026-11-18 用户要求：删除【数据使用】和【输入源】。
                RoundedSwitchListTile(
                  compact: true,
                  value: settingsService.showNetworkIndicatorInStatusBar,
                  onChanged: (value) => settingsService.setShowNetworkIndicatorInStatusBar(value),
                  title: Text(localizations.networkIndicator),
                  secondary: Icon(Icons.signal_wifi_4_bar)
                ),
                // 2026-11-18 用户要求：新增【天气】开关，控制首页顶部的
                // 日期/时间/天气框是否显示（缺省为是）。
                RoundedSwitchListTile(
                  compact: true,
                  value: settingsService.showHomeHeader,
                  onChanged: (value) => settingsService.setShowHomeHeader(value),
                  title: Text(localizations.weather),
                  secondary: Icon(Icons.wb_sunny_outlined),
                ),
                RoundedSwitchListTile(
                  compact: true,
                  value: settingsService.showNotificationsWidgetInStatusBar,
                  onChanged: (value) => settingsService.setShowNotificationsWidgetInStatusBar(value),
                  title: Text(localizations.notificationBell),
                  secondary: Icon(Icons.notifications_outlined),
                ),
                if (settingsService.showNotificationsWidgetInStatusBar)
                  RoundedSwitchListTile(
                    compact: true,
                    value: settingsService.autoHideNotificationsWidget,
                    onChanged: (value) => settingsService.setAutoHideNotificationsWidget(value),
                    title: Text(localizations.autoHideNotificationBell),
                    secondary: Icon(Icons.notifications_paused_outlined),
                  ),
                // 2026-11-13 用户要求：删除与天气有关的设置项（天气开关、
                // 降雨预警、温度单位、Breezy Weather 提示）。
                // 2026-11-18：【天气】开关回归，改控首页日期/时间/天气框。
              ],
            ),
          ),
        ],
      );
  }
}
