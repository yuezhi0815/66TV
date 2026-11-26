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

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/widgets/settings/accent_color_page.dart';
import 'package:flauncher/widgets/settings/themes_page.dart';
import 'package:flutter/material.dart';

/// 主题面板：【形状】【颜色】内容直接平铺，无需再进入下一级。
/// 应用页背景（原「背景色/背景图案」）2026-11-21 起移至壁纸设置页
/// 「应用页设置」区，本页不再包含。
class ThemePanelPage extends StatelessWidget {
  static const String routeName = "theme_panel";

  const ThemePanelPage({super.key});

  Widget _sectionTitle(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(localizations.themes, style: const TextStyle(fontSize: 20)),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(context, localizations.cornerRadiusLabel),
                const ThemesOptions(),
                _sectionTitle(context, localizations.colorLabel),
                const AccentColorOptions(autofocusGrid: false),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
