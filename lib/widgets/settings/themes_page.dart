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
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';

import '../../providers/settings_service.dart';

class ThemesPage extends StatelessWidget {
  static const String routeName = "themes_panel";

  const ThemesPage({super.key});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(AppLocalizations.of(context)!.themes, style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          const Expanded(child: SingleChildScrollView(child: ThemesOptions())),
        ],
      );
}

/// 圆角（主题形状）选项列表，可内嵌平铺到上级页面。
class ThemesOptions extends StatelessWidget {
  const ThemesOptions({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<SettingsService, String>(
      selector: (_, settingsService) => settingsService.themes,
      builder: (context, currentShape, _) {
        final settingsService = context.read<SettingsService>();
        final bool isAnySelected = currentShape == 'modern' ||
            currentShape == 'premium' ||
            currentShape == 'glow' ||
            currentShape == 'squircle' ||
            currentShape == 'classic' ||
            currentShape == 'minimal' ||
            currentShape == 'capsule';

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          crossAxisCount: 2,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
          childAspectRatio: 2.2,
          children: [
            _ShapeRadioTile(
                      title: AppLocalizations.of(context)!.themeNameModern,
                      value: 'modern',
                      groupValue: currentShape,
                      onChanged: (value) => settingsService.setThemes(value!),
                      autofocus: currentShape == 'modern' || !isAnySelected,
                    ),
                    _ShapeRadioTile(
                      title: AppLocalizations.of(context)!.themeNamePremium,
                      value: 'premium',
                      groupValue: currentShape,
                      onChanged: (value) => settingsService.setThemes(value!),
                      autofocus: currentShape == 'premium',
                    ),
                    _ShapeRadioTile(
                      title: AppLocalizations.of(context)!.themeNameGlow,
                      value: 'glow',
                      groupValue: currentShape,
                      onChanged: (value) => settingsService.setThemes(value!),
                      autofocus: currentShape == 'glow',
                    ),
                    _ShapeRadioTile(
                      title: AppLocalizations.of(context)!.themeNameSquircle,
                      value: 'squircle',
                      groupValue: currentShape,
                      onChanged: (value) => settingsService.setThemes(value!),
                      autofocus: currentShape == 'squircle',
                    ),
                    _ShapeRadioTile(
                      title: AppLocalizations.of(context)!.themeNameClassic,
                      value: 'classic',
                      groupValue: currentShape,
                      onChanged: (value) => settingsService.setThemes(value!),
                      autofocus: currentShape == 'classic',
                    ),
                    _ShapeRadioTile(
                      title: AppLocalizations.of(context)!.themeNameMinimal,
                      value: 'minimal',
                      groupValue: currentShape,
                      onChanged: (value) => settingsService.setThemes(value!),
                      autofocus: currentShape == 'minimal',
                    ),
                    _ShapeRadioTile(
                      title: AppLocalizations.of(context)!.themeNameCapsule,
                      value: 'capsule',
                      groupValue: currentShape,
                      onChanged: (value) => settingsService.setThemes(value!),
                      autofocus: currentShape == 'capsule',
                    ),
          ],
        );
      },
    );
  }
}

class _ShapeRadioTile extends StatefulWidget {
  final String title;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;
  final bool autofocus;

  const _ShapeRadioTile({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.autofocus = false,
  });

  @override
  State<_ShapeRadioTile> createState() => _ShapeRadioTileState();
}

class _ShapeRadioTileState extends State<_ShapeRadioTile> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.value == widget.groupValue;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return RepaintBoundary(
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            widget.onChanged(widget.value);
            return null;
          }),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) {
            widget.onChanged(widget.value);
            return null;
          }),
        },
        child: Focus(
          autofocus: widget.autofocus,
          onFocusChange: (hasFocus) {
            setState(() {
              _hasFocus = hasFocus;
            });
            if (hasFocus) {
              Scrollable.ensureVisible(
                context,
                alignment: 0.5,
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
              );
            }
          },
          child: GestureDetector(
            onTap: () {
              widget.onChanged(widget.value);
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: _hasFocus ? Colors.white.withOpacity(0.05) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: _hasFocus
                    ? Border.all(color: primaryColor, width: 2)
                    : Border.all(color: Colors.transparent, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_circle, color: primaryColor)
                  else
                    Icon(Icons.circle_outlined, color: Colors.white38),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
