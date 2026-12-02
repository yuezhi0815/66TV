import 'package:flauncher/widgets/settings/applications_panel_page.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flutter/material.dart';
import 'package:flauncher/l10n/app_localizations.dart';

import 'ensure_visible.dart';

/// Semi-transparent gray panel behind a category's apps, so rows and grids
/// read clearly over any wallpaper. Content is clipped to the panel's
/// rounded rectangle: apps at the edges terminate at the panel instead of
/// bleeding onto the screen margins.
Widget categoryPanel(Widget child) => Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: child,
    );

Widget categoryContainerEmptyState(BuildContext context, {bool autofocus = false}) {
  AppLocalizations localizations = AppLocalizations.of(context)!;

  return SizedBox(
    height: 110,
    child: EnsureVisible(
      // This specific alignment value is not only
      // to center the focused card in the row while
      // scrolling, but to prevent the topmost category
      // title to be hidden by the content above it when
      // scrolling from the app bar. How it relates to this,
      // I don't know
      alignment: 0.5,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Focus(
              autofocus: autofocus,
              child: Builder(
                builder: (context) {
                  final focused = Focus.of(context).hasFocus;
                  return Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: focused
                    ? BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      )
                    : BorderSide.none,
              ),
              child: InkWell(
                focusColor: Colors.transparent,
                // 2026-12-02 用户要求：点击进入 设置 → 应用。
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => SettingsPanel(initialRoute: ApplicationsPanelPage.routeName),
                ),
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(
                    child: Text(
                      localizations.textEmptyCategory,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
