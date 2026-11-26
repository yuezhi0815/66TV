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

import 'dart:math';

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/widgets/app_card.dart';
import 'package:flauncher/widgets/localized_category_name.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';

import '../models/app.dart';
import '../models/category.dart';
import '../providers/settings_service.dart';
import 'category_container_common.dart';

class AppsGrid extends StatefulWidget
{
  final Category category;
  final List<App> applications;

  final bool isFirstSection;

  AppsGrid({
    Key? key,
    required this.category,
    required this.applications,
    this.isFirstSection = false,
  }) : super(key: key);

  @override
  State<AppsGrid> createState() => _AppsGridState();
}

class _AppsGridState extends State<AppsGrid>
{
  // The focused card is painted last so its (scaled up) visual overlaps the
  // neighbouring cards.
  int? _focusedIndex;

  List<int> _displayOrder() {
    final n = widget.applications.length;
    final order = List<int>.generate(n, (i) => i);
    final f = _focusedIndex;
    if (f != null && f >= 0 && f < n) {
      order.remove(f);
      order.add(f);
    }
    return order;
  }

  @override
  Widget build(BuildContext context) {
    Widget categoryContent;
    if (widget.applications.isEmpty) {
      categoryContent = categoryPanel(categoryContainerEmptyState(context, autofocus: widget.isFirstSection));
    }
    else {
      final order = _displayOrder();
      // 2026-11-16 用户：显示名称时间距偏大、不显示时偏小 → 间距与名称开关联动。
      final showNames = context.select<SettingsService, bool>((s) => s.showAppNamesBelowIcons);
      categoryContent = categoryPanel(GridView.custom(
        clipBehavior: Clip.none,
        physics: const NeverScrollableScrollPhysics(),
        primary: false,
        shrinkWrap: true,
        gridDelegate: _buildSliverGridDelegate(showNames),
        padding: const EdgeInsets.all(20),
        childrenDelegate: SliverChildBuilderDelegate(
          childCount: order.length,
          findChildIndexCallback: (key) => _findChildIndexInOrder(key, order),
          (context, position) {
            final index = order[position];
            final isFirstInRow = index % widget.category.columnsCount == 0;
            final isLastInRow = index % widget.category.columnsCount == widget.category.columnsCount - 1 || index == widget.applications.length - 1;

            return AppCard(
              key: ValueKey<String>(widget.applications[index].packageName),
              index: index,
              category: widget.category,
              application: widget.applications[index],
              autofocus: index == 0,
              // Favorites' UP goes to the clock/weather header via
              // geometric traversal, not straight to the status bar
              // (2026-11-15 用户要求).
              handleUpNavigationToSettings: widget.isFirstSection &&
                  index < widget.category.columnsCount &&
                  widget.category.name != 'Favorites',
              isFirstInRow: isFirstInRow,
              isLastInRow: isLastInRow,
              // z-order raising disabled: reordering ListView children breaks
                  // focus traversal between categories (fallback widget-order path).
                  // onFocusChange intentionally not wired.
              onMove: (direction) => _onMove(context, direction, widget.applications[index]),
              onMoveEnd: () => _saveOrder(context),
              onMoveCancel: () => _cancelOrder(context),
            );
          }
        )
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Selector<SettingsService, (bool, bool)>(
          selector: (context, service) =>
              (service.showCategoryTitles, service.showCategoryAppCount),
          builder: (context, settings, _) {
            final (showCategoriesTitle, showCategoryAppCount) = settings;
            // The Favorites row sits on the home page where a title is noise.
            if (showCategoriesTitle && widget.category.name != 'Favorites') {
              return Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: Row(
                  children: [
                    Text(localizedCategoryName(widget.category.name, AppLocalizations.of(context)!),
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge!
                          .copyWith(shadows: [const Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 8)])
                    ),
                    if (showCategoryAppCount) ...[
                      const SizedBox(width: 8),
                      Text('•  ${widget.applications.length}',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(color: Colors.white54)
                      ),
                    ],
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          }
        ),
        categoryContent
      ],
    );
  }


  int? _findChildIndexInOrder(Key key, List<int> order) {
    final valueKey = key as ValueKey<String>;
    final index = widget.applications.indexWhere((app) => app.packageName == valueKey.value);
    return index >= 0 ? order.indexOf(index) : null;
  }

  void _onMove(BuildContext context, AxisDirection direction, App movingApp) {
    final index = widget.applications.indexOf(movingApp);
    if (index == -1) return;

    final currentRow = (index / widget.category.columnsCount).floor();
    final totalRows = ((widget.applications.length - 1) / widget.category.columnsCount).floor();

    int? newIndex;
    switch (direction) {
      case AxisDirection.up:
        if (currentRow > 0) {
          newIndex = index - widget.category.columnsCount;
        }
        // At top boundary - do nothing
        break;
      case AxisDirection.right:
        if (index < widget.applications.length - 1) {
          newIndex = index + 1;
        }
        break;
      case AxisDirection.down:
        if (currentRow < totalRows) {
          newIndex = min(index + widget.category.columnsCount, widget.applications.length - 1);
        }
        // At bottom boundary - do nothing
        break;
      case AxisDirection.left:
        if (index > 0) {
          newIndex = index - 1;
        }
        break;
    }
    if (newIndex != null) {
      final appsService = context.read<AppsService>();
      appsService.setPendingReorderFocus(movingApp.packageName, widget.category.id, newIndex);
      appsService.reorderApplication(widget.category, index, newIndex);
    }
  }

  void _saveOrder(BuildContext context) {
    final appsService = context.read<AppsService>();
    appsService.saveApplicationOrderInCategory(widget.category);
  }

  void _cancelOrder(BuildContext context) {
    final appsService = context.read<AppsService>();
    appsService.cancelReorderApplication(widget.category);
  }

  // 显示名称时 2dp（用户反馈 6dp 仍大）；不显示时 20dp（用户确认合适）。
  SliverGridDelegate _buildSliverGridDelegate(bool showNames) => SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.category.columnsCount,
        childAspectRatio: 16 / 9,
        mainAxisSpacing: 24,
        crossAxisSpacing: showNames ? 2 : 20,
      );

}
