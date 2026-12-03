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
import 'dart:io';

import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/providers/remote_background_service.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flauncher/custom_traversal_policy.dart';
import 'package:flauncher/widgets/settings/wallpaper_source_widgets.dart';
import 'package:flauncher/widgets/settings/gradient_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';

import 'package:flauncher/widgets/rounded_switch_list_tile.dart';

/// 壁纸设置页（2026-11-21 用户要求改版）：分两个区——
/// 【首页设置】= 原有壁纸（home 通道）设置（图源/更新频率/换一张/生效/预览）；
/// 【应用页设置】= 原主题页「背景图案」（apps 通道背景），版式与首页一致。
/// 屏保设置已移除（沿用壁纸通道）。
class WallpaperPanelPage extends StatelessWidget {
  static const String routeName = "wallpaper_panel";

  const WallpaperPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    // 面板自带 RowByRow 遍历组（2026-12-02 用户反馈「壁纸类别无法聚焦」）:
    // 此前面板内无 FocusTraversalGroup，nearestScope 落到 flauncher 全局组，
    // 主屏卡片等节点参与候选，DPAD 下移时跳过类别网格。包一层后本面板
    // 内所有节点（含类别 grid 的 Focus）统一按 RowByRow 遍历。
    return FocusTraversalGroup(
      policy: RowByRowTraversalPolicy(),
      child: Column(
      children: [
        Text(localizations.wallpaper,
            style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        const Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HomeChannelSection(),
                // 区域间分隔线（2026-11-21 用户要求）。
                Divider(color: Colors.white24, thickness: 1, height: 1),
                _AppsChannelSection(),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }
}

/// 「模糊处理」（2026-11-23 用户要求）：对背景图片叠加毛玻璃，下拉选 0-5 级
///（0 = 不模糊），级别实时写入 SettingsService 并在 flauncher 背景层生效。
class _BlurSection extends StatelessWidget {
  const _BlurSection();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final settings = context.watch<SettingsService>();
    // 2026-11-24 用户要求：整行版式与下方数据源下拉框（SourceDropdown）
    // 完全统一——同 padding/图标尺寸/间距，下拉框同宽 kDropdownWidth 并居中。
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.blur_on, size: 20),
          const SizedBox(width: 8),
          Text(localizations.wallpaperBlur,
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            // 2026-12-02 用户要求：下拉框右对齐（面板行内统一靠右）。
            child: Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: kDropdownWidth,
                child: DropdownButtonFormField<int>(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2)),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    isDense: true,
                  ),
                  value: settings.wallpaperBlurLevel,
                  isDense: true,
                  isExpanded: true,
                  items: [for (int i = 0; i <= 5; i++) i]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          // 2026-11-24 用户要求：0 显示「不处理」。
                          child: Center(
                            child: Text(
                                value == 0
                                    ? localizations.wallpaperBlurOff
                                    : value.toString(),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => settings.setWallpaperBlurLevel(value!),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 「应用页设置」：第二页（应用页）背景（apps 通道），2026-11-21 从主题页
/// 「背景图案」迁入。数据源三选（系统自带=远程「背景色」图池 / 本地文件夹 /
/// 用户自定义 URL）→ 来源设置 → 换一张/生效 → 图片预览；无自动切换。
class _AppsChannelSection extends StatelessWidget {
  const _AppsChannelSection();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WallpaperPanelPageSectionTitle(localizations.wallpaperAppsSection),
        Consumer<SettingsService>(
          builder: (context, settings, _) {
            var source = settings.backgroundSourceType;
            // 旧数据可能为 none/url（从未用过新背景设置 / 2026-11-21 用户要求
            // 移除「用户自定义」项）：界面按「系统自带」显示，用户一旦改动
            // 即落盘为具体图源。
            if (source == WALLPAPER_SOURCE_NONE ||
                source == WALLPAPER_SOURCE_URL) {
              source = WALLPAPER_SOURCE_BUILTIN;
            }
            return Column(
              children: [
                SourceDropdown(
                  label: localizations.wallpaperSource,
                  value: source,
                  // 2026-11-21 用户要求：应用页数据源只留 系统自带/本地文件夹。
                  includeUrl: false,
                  // 2026-12-02 修复②：切图源不再自动取图写通道。旧行为
                  // （fetchNowWithSnack）会把文件写成池图/夹图，而「当前使用」
                  // 角标仍指着旧点选 → 再次分叉；亦违反 11-21「点选即生效」。
                  // 文件缺失由 init 填充兜底，网格点选即写。
                  onChanged: settings.setBackgroundSourceType,
                ),
                if (source == WALLPAPER_SOURCE_FOLDER)
                  FolderPickerTile(
                    label: localizations.wallpaperFolderPath,
                    path: settings.backgroundFolderPath,
                    onPicked: (v) => settings.setBackgroundFolderPath(v),
                  ),
                // 2026-11-21 用户要求：应用页设置去掉「换一张/生效」，系统自带
                // 与本地文件夹统一两列网格、点选即生效。
                if (source == WALLPAPER_SOURCE_BUILTIN)
                  const _AppsPreviewGrid()
                else
                  const _AppsFolderGrid(),
                // 应用页背景无自动切换（2026-11-21 用户要求）：不显示更新频率下拉。
              ],
            );
          },
        ),
      ],
    );
  }
}

/// 「系统自带」应用页背景的两列缩略图网格（2026-11-21 用户要求）：点选
/// 条目 → 直接下载并生效（去掉换一张/生效两步流）；选中项=当前生效图。
/// 焦点=主题色框；当前生效条目=琥珀色框+角标区分。
class _AppsPreviewGrid extends StatelessWidget {
  const _AppsPreviewGrid();

  @override
  Widget build(BuildContext context) {
    final remote = context.watch<RemoteBackgroundService>();
    final service = context.watch<WallpaperService>();
    final items = remote.itemsFor(RemoteBackgroundService.targetCategory);
    final selectedUrl = service.appliedRefFor(WallpaperService.channelApps);

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          remote.loading
              ? AppLocalizations.of(context)!.loadingCategoriesLabel
              : (remote.error != null
                  ? AppLocalizations.of(context)!
                      .failedToLoadCategoriesWithError('${remote.error}')
                  : AppLocalizations.of(context)!.failedToLoadCategories),
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Colors.white38),
        ),
      );
    }

    // 2026-11-23 用户要求修复 DPAD 遍历跳项：嵌套 FocusTraversalGroup 会把
    // 网格 Focus 节点隔离到独立 traversal scope，外层 RowByRowTraversalPolicy
    // 的候选枚举（nearestScope.traversalDescendants）看不到它们。去壳并入外层。
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 96,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => _AppsPreviewTile(
          item: items[i],
          selected: items[i].url == selectedUrl,
          onPick: () async {
            debugPrint(
                "LTV-WP apps tile pick: url=${items[i].url} idx=$i");
            // 即时反馈：下载大图可能耗时数秒，先提示应用中，完成后再弹
            // 成功/失败，消除提示滞后感（2026-12-02 用户反馈）。
            ScaffoldMessenger.of(context).showSnackBar(
              imageSnackBar(
                content: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text("应用中..."),
                  ],
                ),
              ),
            );
            final ok = await context
                .read<WallpaperService>()
                .applyRemoteItem(WallpaperService.channelApps, items[i]);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              imageSnackBar(
                content: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
                        color: ok ? Colors.lightGreenAccent : Colors.redAccent),
                    const SizedBox(width: 8),
                    Text(ok
                        ? AppLocalizations.of(context)!.appliedLabel
                        : AppLocalizations.of(context)!.applyFailedLabel),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AppsPreviewTile extends StatelessWidget {
  final RemoteBackgroundItem item;
  final bool selected;
  final VoidCallback onPick;

  const _AppsPreviewTile({
    required this.item,
    required this.selected,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final amber = const Color(0xFFF7B500);
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent:
            CallbackAction<ActivateIntent>(onInvoke: (_) => onPick()),
        ButtonActivateIntent:
            CallbackAction<ButtonActivateIntent>(onInvoke: (_) => onPick()),
      },
      child: Focus(
        onFocusChange: (hasFocus) {
          if (hasFocus) {
            Scrollable.ensureVisible(
              context,
              alignment: 0.5,
              duration: const Duration(milliseconds: 120),
            );
          }
        },
        child: Builder(
          builder: (context) {
            final focused = Focus.of(context).hasFocus;
            return GestureDetector(
              onTap: onPick,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  // 2026-12-02: selected uses check badge only, no border,
                  // so it cannot be mistaken for a second focus ring.
                  border: Border.all(
                    color: focused ? primary : Colors.white24,
                    width: focused ? 2 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // 2026-12-03 缩略图：优先用本地缓存小图（「背景色」类别
                      // APK 端后台生成），未命中回退网络全图。
                      if (item.thumbnailFile != null)
                        Image.file(
                          File(item.thumbnailFile!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.network(
                            item.thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.white.withOpacity(0.04),
                              child: const Icon(Icons.broken_image_outlined,
                                  color: Colors.white38),
                            ),
                          ),
                        )
                      else
                        Image.network(
                          item.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.white.withOpacity(0.04),
                            child: const Icon(Icons.broken_image_outlined,
                                color: Colors.white38),
                          ),
                        ),
                      if (selected)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: amber,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.check,
                                size: 14, color: Colors.black),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 「本地文件夹」应用页背景的两列缩略图网格（2026-11-21 用户要求：与
/// 系统自带同版式，点选即生效）：文件缩略图直读，选中项=琥珀框+角标。
class _AppsFolderGrid extends StatelessWidget {
  const _AppsFolderGrid();

  @override
  Widget build(BuildContext context) {
    final service = context.watch<WallpaperService>();
    return FutureBuilder<List<String>>(
      future: service.folderImagePaths(WallpaperService.channelApps),
      builder: (context, snap) {
        final paths = snap.data ?? [];
        if (paths.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              snap.connectionState == ConnectionState.waiting
                  ? AppLocalizations.of(context)!.loadingCategoriesLabel
                  : AppLocalizations.of(context)!.failedToLoadCategories,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.white38),
            ),
          );
        }
        final applied = service.appliedRefFor(WallpaperService.channelApps);
        // 2026-11-23 同 _AppsPreviewGrid：去嵌套 FocusTraversalGroup 壳，
        // 焦点节点并入外层 RowByRowTraversalPolicy scope，避免 DPAD 跳项。
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 96,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: paths.length,
            itemBuilder: (_, i) => _AppsFolderTile(
              path: paths[i],
              selected: paths[i] == applied,
              onPick: () async {
                debugPrint("LTV-WP apps folder tile pick: idx=$i");
                final ok = await context
                    .read<WallpaperService>()
                    .applyFolderImage(WallpaperService.channelApps, paths[i]);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  imageSnackBar(
                    content: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                            ok
                                ? Icons.check_circle_outline
                                : Icons.error_outline,
                            color: ok
                                ? Colors.lightGreenAccent
                                : Colors.redAccent),
                        const SizedBox(width: 8),
                        Text(ok
                            ? AppLocalizations.of(context)!.appliedLabel
                            : AppLocalizations.of(context)!.applyFailedLabel),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _AppsFolderTile extends StatelessWidget {
  final String path;
  final bool selected;
  final VoidCallback onPick;

  const _AppsFolderTile({
    required this.path,
    required this.selected,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    const amber = Color(0xFFF7B500);
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent:
            CallbackAction<ActivateIntent>(onInvoke: (_) => onPick()),
        ButtonActivateIntent:
            CallbackAction<ButtonActivateIntent>(onInvoke: (_) => onPick()),
      },
      child: Focus(
        onFocusChange: (hasFocus) {
          if (hasFocus) {
            Scrollable.ensureVisible(
              context,
              alignment: 0.5,
              duration: const Duration(milliseconds: 120),
            );
          }
        },
        child: Builder(
          builder: (context) {
            final focused = Focus.of(context).hasFocus;
            return GestureDetector(
              onTap: onPick,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  // 2026-12-02: selected uses check badge only, no border,
                  // so it cannot be mistaken for a second focus ring.
                  border: Border.all(
                    color: focused ? primary : Colors.white24,
                    width: focused ? 2 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        File(path),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.white.withOpacity(0.04),
                          child: const Icon(Icons.broken_image_outlined,
                              color: Colors.white38),
                        ),
                      ),
                      if (selected)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: amber,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.check,
                                size: 14, color: Colors.black),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 节标题：2026-11-21 用户要求加底色，与下方子选项区分。
class WallpaperPanelPageSectionTitle extends StatelessWidget {
  final String title;
  const WallpaperPanelPageSectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      );
}

/// 壁纸 (home page) channel. Source "none" keeps the classic manual mode:
/// gradient / single picture / time-based day-night pictures.
class _HomeChannelSection extends StatelessWidget {
  const _HomeChannelSection();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WallpaperPanelPageSectionTitle(localizations.wallpaperHomeSection),
        Consumer<SettingsService>(
          builder: (_, settings, __) {
            final source = settings.wallpaperSourceType;
            return Column(
              children: [
                // 「模糊处理」只作用于首页背景（2026-12-02 用户要求）：
                // 移入主页设置区、数据源下方；与【应用页设置】完全独立。
                const _BlurSection(),
                SourceDropdown(
                  label: localizations.wallpaperSource,
                  value: source,
                  autofocus: true,
                  onChanged: (v) async {
                    await settings.setWallpaperSourceType(v);
                    if (v == WALLPAPER_SOURCE_URL) {
                      // 2026-11-21 用户要求：切到「用户自定义」先恢复缺省内置壁纸，
                      // 自定义 URL 验证通过前不残留旧图/黑屏。clearChannelImage
                      // 内部会把首页背景重置为 defaultWallpaperAsset。
                      await context
                          .read<WallpaperService>()
                          .clearChannelImage(WallpaperService.channelHome);
                    }
                    await fetchNowWithSnack(
                        context, WallpaperService.channelHome);
                  },
                ),
                if (source == WALLPAPER_SOURCE_BUILTIN) ...[
                  // 系统自带：/wallpaper/all 类别两列多选，勾选类别并集 = 图池。
                  const _BuiltinCategorySection(),
                ],
                if (source == WALLPAPER_SOURCE_URL)
                  WallpaperTextFieldTile(
                    icon: Icons.link,
                    label: localizations.wallpaperUrl,
                    initialValue: settings.wallpaperUrl,
                    hint: localizations.wallpaperUrlHint,
                    onChanged: (v) async {
                      await settings.setWallpaperUrl(v);
                      if (v.trim().isEmpty) {
                        // URL 清空 = 回到缺省内置壁纸（2026-11-21 用户要求）。
                        await context
                            .read<WallpaperService>()
                            .clearChannelImage(WallpaperService.channelHome);
                      }
                    },
                  ),
                if (source == WALLPAPER_SOURCE_FOLDER) ...[
                  FolderPickerTile(
                    label: localizations.wallpaperFolderPath,
                    path: settings.wallpaperFolderPath,
                    onPicked: (v) => settings.setWallpaperFolderPath(v),
                  ),
                ],
                if (source == WALLPAPER_SOURCE_NONE) ...[
                  FocusableSettingsTile(
                    leading: const Icon(Icons.gradient),
                    title: Text(localizations.gradient,
                        style: Theme.of(context).textTheme.bodyMedium),
                    onPressed: () => Navigator.of(context)
                        .pushNamed(GradientPanelPage.routeName),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(Icons.insert_drive_file_outlined),
                    title: Text(localizations.picture,
                        style: Theme.of(context).textTheme.bodyMedium),
                    onPressed: () => pickWallpaperWithExplorer(
                        context, (s) => s.pickWallpaper()),
                  ),
                  RoundedSwitchListTile(
                    title: Text(localizations.timeBasedWallpaper),
                    secondary: const Icon(Icons.access_time),
                    value: settings.timeBasedWallpaperEnabled,
                    onChanged: (value) =>
                        settings.setTimeBasedWallpaperEnabled(value),
                  ),
                  if (settings.timeBasedWallpaperEnabled) ...[
                    FocusableSettingsTile(
                      leading: const Icon(Icons.wb_sunny),
                      title: Text(localizations.pickDayWallpaper),
                      onPressed: () => pickWallpaperWithExplorer(
                          context, (s) => s.pickWallpaperDay()),
                    ),
                    FocusableSettingsTile(
                      leading: const Icon(Icons.nights_stay),
                      title: Text(localizations.pickNightWallpaper),
                      onPressed: () => pickWallpaperWithExplorer(
                          context, (s) => s.pickWallpaperNight()),
                    ),
                  ],
                ] else ...[
                  // 自动更新开关已并入「更新频率」（0=不更新，2026-11-21 用户
                  // 要求）：频率为 0 时显示手动换图/生效/预览，>0 时系统自动轮播。
                  if (!settings.autoUpdateWallpaper) ...[
                    // 换一张 / 生效 同行（2026-11-14 用户要求）：不再需要
                    // “先点换一张再点生效”的纵向长流程，两按钮并排。
                    Row(
                      children: [
                        Expanded(
                          child: NextImageTile(
                            channel: WallpaperService.channelHome,
                            sourceType: source,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                            child: ApplyPreviewTile(
                                channel: WallpaperService.channelHome)),
                      ],
                    ),
                    const PreviewSection(channel: WallpaperService.channelHome),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: IntervalDropdown(
                      label: localizations.wallpaperUpdateInterval,
                      value: settings.wallpaperUpdateIntervalMinutes,
                      onChanged: (v) =>
                          settings.setWallpaperUpdateIntervalMinutes(v),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// 屏保设置：只保留启动超时（0=不启动）。屏保画面与轮播直接复用壁纸通道。
/// 「系统自带」图源（2026-11-13 改版）：与主题页「背景色」同一接口
/// /wallpaper/all，类别以两列网格显示，OK 勾选/取消（可多选，空选=全部）。
/// 「换一张」与自动切换在勾选类别的并集内轮转。
class _BuiltinCategorySection extends StatelessWidget {
  const _BuiltinCategorySection();

  @override
  Widget build(BuildContext context) {
    final remote = context.watch<RemoteBackgroundService>();
    final settings = context.watch<SettingsService>();
    final names = remote.categoryNames;
    final selected = settings.wallpaperCategories;

    // 2026-11-23 用户要求修复：数据源↓直达换一张、跳过类别网格。
    // 根因=嵌套 FocusTraversalGroup 把网格 Focus 隔离到独立 traversal
    // scope，外层 RowByRowTraversalPolicy 候选枚举不到。去壳并入外层。
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 16),
              const Icon(Icons.category_outlined, size: 20),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.wallpaperCategoryMultiSelect,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 6),
          if (names.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                remote.loading
                    ? AppLocalizations.of(context)!.loadingCategoriesLabel
                    : (remote.error != null
                        ? AppLocalizations.of(context)!
                            .failedToLoadCategoriesWithError('${remote.error}')
                        : AppLocalizations.of(context)!.failedToLoadCategories),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.white38),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 54,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: names.length,
                itemBuilder: (_, i) => _CategoryToggleTile(
                  name: names[i],
                  count: remote.itemsFor(names[i]).length,
                  selected: selected.contains(names[i]),
                  onToggle: () {
                    final next = List<String>.from(selected);
                    if (next.contains(names[i])) {
                      next.remove(names[i]);
                    } else {
                      next.add(names[i]);
                    }
                    settings.setWallpaperCategories(next);
                    // 空选 = 恢复缺省图：异步清旧文件，不阻塞 UI。
                    if (next.isEmpty) {
                      unawaited(context
                          .read<WallpaperService>()
                          .clearChannelImage(WallpaperService.channelHome));
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 单个类别磁贴：自定义大字号（类别名必须一眼可读），焦点主题色框、
/// 选中=勾选图标（无黄框，2026-11-14 用户要求），OK 切换。
/// Focus 上需 ensureVisible（网格在滚动面板内）。
class _CategoryToggleTile extends StatelessWidget {
  final String name;
  final int count;
  final bool selected;
  final VoidCallback onToggle;

  const _CategoryToggleTile({
    required this.name,
    required this.count,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    // Actions 包裹：DPAD 中键(OK) 走 ActivateIntent 触发 onToggle——
    // 裸 GestureDetector 只认触摸，遥控器按 OK 无响应（2026-11-13 实测）。
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent:
            CallbackAction<ActivateIntent>(onInvoke: (_) => onToggle()),
        ButtonActivateIntent:
            CallbackAction<ButtonActivateIntent>(onInvoke: (_) => onToggle()),
      },
      child: Focus(
        onFocusChange: (hasFocus) {
          if (hasFocus) {
            Scrollable.ensureVisible(
              context,
              alignment: 0.5,
              duration: const Duration(milliseconds: 120),
            );
          }
        },
        child: Builder(
          builder: (context) {
            final focused = Focus.of(context).hasFocus;
            final amber = const Color(0xFFF7B500);
            final primary = Theme.of(context).colorScheme.primary;
            return GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: focused
                      ? Colors.white.withOpacity(0.10)
                      : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    // 焦点=主题色框；选中不再画框（勾选图标已表意，避免与焦点混淆）。
                    color: focused ? primary : Colors.white24,
                    width: focused ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      size: 22,
                      color: selected ? amber : Colors.white70,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      "$count",
                      style:
                          const TextStyle(fontSize: 14, color: Colors.white38),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
