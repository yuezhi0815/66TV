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

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/widgets/app_card.dart';
import 'package:flauncher/widgets/category_container_common.dart';
import 'package:flauncher/widgets/localized_category_name.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';

import '../models/app.dart';
import '../models/category.dart';
import '../providers/settings_service.dart';

class CategoryRow extends StatefulWidget
{
  final Category category;
  final List<App> applications;

  final bool isFirstSection;

  CategoryRow({
    Key? key,
    required this.category,
    required this.applications,
    this.isFirstSection = false,
  }) : super(key: key);

  @override
  State<CategoryRow> createState() => _CategoryRowState();
}

class _CategoryRowState extends State<CategoryRow>
{
  // The focused card is painted last so its (scaled up) visual overlaps the
  // neighbouring cards.
  int? _focusedIndex;

  // 2026-11-20 最近使用排序焦点恢复：把刚启动的应用滚回视野，让卡片重建后
  // 接管焦点（见 AppCard._consumePendingLaunchFocus）。
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CategoryRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 最近使用分类：进入应用后该应用被排到最前，原焦点卡片可能滚出懒加载
    // 窗口被卸载 → 返回时焦点丢失。只要本行持有未消费的待恢复焦点，每次
    // 重建都安排一次恢复滚动（已在视口时内部守卫会直接返回，不会重复动画），
    // 卡片构建后消费标记并自行 requestFocus。
    final appsService = context.read<AppsService>();
    final pending = appsService.pendingLaunchFocusPackage;
    if (pending == null ||
        appsService.pendingLaunchFocusCategoryId != widget.category.id ||
        !widget.applications.any((a) => a.packageName == pending)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _restorePendingFocusScroll());
  }

  void _restorePendingFocusScroll() {
    if (!mounted) return;
    final appsService = context.read<AppsService>();
    final pending = appsService.pendingLaunchFocusPackage;
    if (pending == null ||
        appsService.pendingLaunchFocusCategoryId != widget.category.id ||
        !_scrollController.hasClients) {
      return;
    }
    final index = widget.applications.indexWhere((a) => a.packageName == pending);
    if (index < 0) return;
    final position = _scrollController.position;
    final itemWidth = _estimateItemWidth();
    if (itemWidth <= 0) return;
    final target = (index * itemWidth + itemWidth / 2 - position.viewportDimension / 2)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    // 已在视口附近则不打扰（卡片若已构建会自行消费标记）。
    if ((target - position.pixels).abs() < 1.0) {
      return;
    }
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  double _estimateItemWidth() {
    // ListView 上下 padding 各 8；卡片 16:9；子项左右 padding 各 10。
    // 仅作估算把目标滚回视野，精确位置由卡片聚焦后的 ensureVisible 校准。
    final h = widget.category.rowHeight - 16;
    if (h <= 0) return 0;
    return h * 16 / 9 + 20;
  }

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
      categoryContent = categoryPanel(SizedBox(
        height: widget.category.rowHeight.toDouble(),
        child: ListView.custom(
          clipBehavior: Clip.none,
          physics: const ClampingScrollPhysics(),
          cacheExtent: 240.0,
          padding: const EdgeInsets.all(8),
          scrollDirection: Axis.horizontal,
          controller: _scrollController,
          childrenDelegate: SliverChildBuilderDelegate(
            childCount: order.length,
            findChildIndexCallback: (key) => _findChildIndexInOrder(key, order),
            (context, position) {
              final index = order[position];
              return Padding(
                key: ValueKey<String>(widget.applications[index].packageName),
                // 2026-11-16 用户反馈行内卡片左右间距偏大：14→10。
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: AppCard(
                  index: index,
                  category: widget.category,
                  application: widget.applications[index],
                  autofocus: index == 0,
                  // Favorites' UP goes to the clock/weather header via
                  // geometric traversal, not straight to the status bar
                  // (2026-11-15 用户要求).
                  handleUpNavigationToSettings:
                      widget.isFirstSection && widget.category.name != 'Favorites',
                  isFirstInRow: index == 0,
                  isLastInRow: index == widget.applications.length - 1,
                  // z-order raising disabled: reordering ListView children breaks
                  // focus traversal between categories (fallback widget-order path).
                  // onFocusChange intentionally not wired.
                  onMove: (direction) => _onMove(context, direction, widget.applications[index]),
                  onMoveEnd: () => _onMoveEnd(context),
                  onMoveCancel: () => _onMoveCancel(context),
                )
              );
            }
          )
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
    if (key is ValueKey<String>) {
      final index = widget.applications.indexWhere((app) => app.packageName == key.value);
      return index >= 0 ? order.indexOf(index) : null;
    }
    return null;
  }

  void _onMove(BuildContext context, AxisDirection direction, App movingApp) {
    final index = widget.applications.indexOf(movingApp);
    if (index == -1) return;

    int newIndex = 0;

    if (direction == AxisDirection.right && index < widget.applications.length - 1) {
      newIndex = index + 1;
    } else if (direction == AxisDirection.left && index > 0) {
      newIndex = index - 1;
    } else {
      // Ignore UP/DOWN or at boundaries
      return;
    }

    final appsService = context.read<AppsService>();
    appsService.setPendingReorderFocus(movingApp.packageName, widget.category.id, newIndex);
    appsService.reorderApplication(widget.category, index, newIndex);
  }

  void _onMoveEnd(BuildContext context) {
    final appsService = context.read<AppsService>();
    appsService.saveApplicationOrderInCategory(widget.category);
  }

  void _onMoveCancel(BuildContext context) {
    final appsService = context.read<AppsService>();
    appsService.cancelReorderApplication(widget.category);
  }
}
