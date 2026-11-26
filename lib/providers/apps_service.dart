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
import 'dart:ui' as ui;
import 'dart:collection';
import 'package:collection/collection.dart' as collection;
import 'package:path_provider/path_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_service.dart';

import 'package:drift/drift.dart';
import 'package:flauncher/app_image_type.dart';
import 'package:flauncher/database.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:pool/pool.dart';

import '../models/app.dart';
import '../models/category.dart';

class AppsService extends ChangeNotifier {
  final FLauncherChannel _fLauncherChannel;
  final FLauncherDatabase _database;
  final SettingsService? _settingsService;

  bool _initialized = false;

  List<LauncherSection> _launcherSections = List.empty(growable: true);
  Map<String, App> _applications = Map();
  Map<String, Uint8List> _iconCache = Map();

  /// 本应用自身包名（惰性获取）。磁盘图标/banner 缓存对第三方应用是
  /// 加速手段，但对本应用自身会成为钉死旧资源的陷阱：升级安装后
  /// PackageManager 里的新 icon/banner 已被换，而磁盘缓存仍返回旧图，
  /// 且普通安装无法清除应用私有数据。故本应用自身的图一律不走磁盘缓存。
  String? _selfPackageName;
  Future<bool> _isSelfPackage(String packageName) async {
    try {
      _selfPackageName ??= (await PackageInfo.fromPlatform()).packageName;
    } catch (_) {}
    return _selfPackageName == packageName;
  }
  Map<String, Uint8List> _bannerCache = Map();
  // 无 banner 应用的「图标+主色」合成位图缓存（内存 + 磁盘双份）。
  // 合成后 getAppImage 直接返回 Banner 类型，显示路径与真 banner 一致
  // （单图 cover），避免切页时 Container 色块 + Image 图标两步合成的
  // 「先底色后图标」闪烁。
  final Map<String, Uint8List> _synthesizedBannerCache = {};
  // 成品缓存：banner/icon 字节 → 可直接喂给 Image 的 (类型, ImageProvider, 背景色)。
  // 首页⇄App页切换时整树重建，若无此层，即使字节命中也要重建 MemoryImage +
  // 重跑主色提取（全图解码+两遍像素扫描），低端盒子上 decoded 图还会被
  // ImageCache 挤出导致二次解码——用户看到的“图标重新加载”。
  final Map<String, (AppImageType, ImageProvider, Color?)> _appImageCache = Map();

  /// 成品失效通知（FLauncher 用来定向重跑 precacheImage）。
  void Function(String packageName)? onAppImageInvalidated;

  Map<int, Category> _categoriesById = Map();
  Map<String, Category>? _categoriesByNameCache;

  void _invalidateCategoryCache() {
    _categoriesByNameCache = null;
  }

  // Cached SharedPreferences instance to avoid repeated disk I/O
  SharedPreferences? _prefs;
  Future<SharedPreferences> get _prefsAsync async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  bool get initialized => _initialized;

  String? _pendingReorderFocusPackage;
  int? _pendingReorderFocusCategoryId;
  int? _pendingReorderFocusIndex;
  String? get pendingReorderFocusPackage => _pendingReorderFocusPackage;
  int? get pendingReorderFocusCategoryId => _pendingReorderFocusCategoryId;
  int? get pendingReorderFocusIndex => _pendingReorderFocusIndex;

  // 2026-11-20 最近使用排序焦点恢复：从某分类启动应用后，lastUsed 排序把该
  // 应用提到最前，原焦点卡片滚出懒加载 ListView 窗口被卸载 → 焦点丢失。
  // 启动时记录（包名+分类 id），返回重建后由 CategoryRow 滚回视野、
  // AppCard 重建后消费并接管焦点。
  String? _pendingLaunchFocusPackage;
  int? _pendingLaunchFocusCategoryId;
  String? get pendingLaunchFocusPackage => _pendingLaunchFocusPackage;
  int? get pendingLaunchFocusCategoryId => _pendingLaunchFocusCategoryId;

  void setPendingLaunchFocus(String packageName, int categoryId) {
    _pendingLaunchFocusPackage = packageName;
    _pendingLaunchFocusCategoryId = categoryId;
  }

  void clearPendingLaunchFocus() {
    _pendingLaunchFocusPackage = null;
    _pendingLaunchFocusCategoryId = null;
  }
  void clearPendingReorderFocusPackage() {
    _pendingReorderFocusPackage = null;
    _pendingReorderFocusCategoryId = null;
    _pendingReorderFocusIndex = null;
  }

  void setPendingReorderFocus(String packageName, int categoryId, int index) {
    _pendingReorderFocusPackage = packageName;
    _pendingReorderFocusCategoryId = categoryId;
    _pendingReorderFocusIndex = index;
  }

  List<App> get applications => UnmodifiableListView(
      _applications.values.sortedBy((application) => application.name));

  List<LauncherSection> get launcherSections =>
      List.unmodifiable(_launcherSections);
  List<Category> get categories => _categoriesById.values
      .map((category) => category.unmodifiable())
      .toList(growable: false);
  SettingsService? get settingsService => _settingsService;

  AppsService(this._fLauncherChannel, this._database, [this._settingsService]) {
    _init();
  }

  Future<void> _init() async {
    await _refreshState(shouldNotifyListeners: false);
    if (_database.wasCreated) {
      await _initDefaultCategories();
    } else {
      await _ensureTvAppsSectionOrder();
      await _ensureFavoritesSectionOnTop();
      await _applyCategoryLayoutDefaults();
    }

    _fLauncherChannel.addAppsChangedListener((event) async {
      String? changedPackageName;
      if (event.containsKey('packageName')) {
        changedPackageName = event['packageName'];
      } else if (event.containsKey('activityInfo')) {
        changedPackageName = event['activityInfo']['packageName'];
      }

      if (changedPackageName != null) {
        _iconCache.remove(changedPackageName);
        _bannerCache.remove(changedPackageName);
        _appImageCache.remove(changedPackageName);
        _dropSynthesizedBanner(changedPackageName);
        onAppImageInvalidated?.call(changedPackageName);
      }

      switch (event["action"]) {
        case "PACKAGE_ADDED":
        case "PACKAGE_CHANGED":
          Map<dynamic, dynamic> applicationInfo = event['activityInfo'];
          await _database.persistApps([_buildAppCompanion(applicationInfo)]);

          App newApp = App.fromSystem(applicationInfo);
          App? existingApp = _applications[newApp.packageName];

          if (existingApp != null) {
            _updateExistingApp(existingApp, newApp);
          } else {
            _applications[newApp.packageName] = newApp;
            final shouldAutoAdd = _settingsService?.autoAddNewApps ?? true;
            if (shouldAutoAdd) {
              final targetCategory =
                  await _findTargetCategoryForNewApp(newApp.sideloaded);
              await addToCategory(newApp, targetCategory,
                  shouldNotifyListeners: false);
            }
          }
          break;
        case "PACKAGES_AVAILABLE":
          List<dynamic> applicationsInfo = event["activitiesInfo"];
          await _database
              .persistApps((applicationsInfo).map(_buildAppCompanion));

          for (Map<dynamic, dynamic> applicationInfo in applicationsInfo) {
            App newApp = App.fromSystem(applicationInfo);
            App? existingApp = _applications[newApp.packageName];

            if (existingApp != null) {
              _updateExistingApp(existingApp, newApp);
            } else {
              _applications[newApp.packageName] = newApp;
            }
            _iconCache.remove(newApp.packageName);
            _bannerCache.remove(newApp.packageName);
            _appImageCache.remove(newApp.packageName);
            _dropSynthesizedBanner(newApp.packageName);
            onAppImageInvalidated?.call(newApp.packageName);
          }
          break;
        case "PACKAGE_REMOVED":
          String packageName = event['packageName'];
          await _database.deleteApps([packageName]);

          // Clear icon cache for removed app
          _iconCache.remove(packageName);
          _bannerCache.remove(packageName);
          _appImageCache.remove(packageName);
          _dropSynthesizedBanner(packageName);
          onAppImageInvalidated?.call(packageName);

          App? application = _applications.remove(packageName);

          if (application != null) {
            for (int categoryId in application.categoryOrders.keys) {
              final category = _categoriesById[categoryId];
              if (category != null) {
                category.applications.remove(application);
              }
            }
          }
          break;
      }

      notifyListeners();
    });

    // 冷启动：从磁盘缓存重建成品记录（零 channel 调用），应用页首帧即命中
    await _warmImageRecordsFromDisk();

    _initialized = true;
    notifyListeners();

    // Pre-cache icons for visible apps
    _preCacheIcons();
  }

  Future<void> _preCacheIcons() async {
    // Only cache apps that are not hidden
    final visibleApps =
        _applications.values.where((app) => !app.hidden).toList();
    final pool = Pool(10);
    for (var app in visibleApps) {
      // Don't await, let it run in background with concurrency limit
      pool.withResource(() => getAppIcon(app.packageName));
      // Also cache banner if it's likely to be needed soon
      pool.withResource(() => getAppBanner(app.packageName));
      // 预热成品（含主色提取），切页首帧同步命中，不闪 loading
      pool.withResource(() => getAppImage(app.packageName));
    }
  }

  void _updateExistingApp(App existingApp, App newApp) {
    newApp.hidden = existingApp.hidden;
    newApp.lastLaunchedAt = existingApp.lastLaunchedAt;
    newApp.categoryOrders = Map.from(existingApp.categoryOrders);
    newApp.action ??= existingApp.action;

    for (int categoryId in newApp.categoryOrders.keys) {
      final category = _categoriesById[categoryId];
      if (category != null) {
        final index = category.applications
            .indexWhere((app) => app.packageName == newApp.packageName);
        if (newApp.hidden) {
          if (index != -1) {
            category.applications.removeAt(index);
          }
        } else {
          if (index != -1) {
            category.applications[index] = newApp;
          } else {
            category.applications.add(newApp);
          }
          sortCategory(category);
        }
      }
    }
    _applications[newApp.packageName] = newApp;
  }

  AppsCompanion _buildAppCompanion(dynamic data) {
    String? version = data["version"];
    if (version == null) {
      version = "";
    }

    return AppsCompanion(
        packageName: Value(data["packageName"]),
        name: Value(data["name"]),
        version: Value(version),
        hidden: const Value.absent());
  }

  Future<void> _initDefaultCategories() {
    final tvApplications = _applications.values
        .where((application) => application.sideloaded == false);
    final nonTvApplications = _applications.values
        .where((application) => application.sideloaded == true);

    return _database.transaction(() async {
      await addCategory("Favorites", shouldNotifyListeners: false);

      int tvCategoryId = await addCategory("TV Apps",
          shouldNotifyListeners: false);
      if (tvApplications.isNotEmpty) {
        Category tvAppsCategory = _categoriesById[tvCategoryId]!;
        await addAllToCategory(tvApplications, tvAppsCategory,
            shouldNotifyListeners: false);
      }

      int nonTvCategoryId = await addCategory(
        "Non-TV Apps",
        shouldNotifyListeners: false,
        rowHeight: 100,
      );
      if (nonTvApplications.isNotEmpty) {
        Category nonTvAppsCategory = _categoriesById[nonTvCategoryId]!;
        await addAllToCategory(nonTvApplications, nonTvAppsCategory,
            shouldNotifyListeners: false);
      }
    });
  }

  /// Ensures that "TV Apps" section is placed above "Non-TV Apps" section by default.
  /// This fixes existing installs where "Non-TV Apps" was previously created at order 0.
  Future<void> _ensureTvAppsSectionOrder() async {
    final prefs = await _prefsAsync;
    const migrationKey = "tv_apps_section_order_default_v1";
    if (prefs.getBool(migrationKey) == true) {
      return;
    }

    int tvAppsIndex = -1;
    int nonTvAppsIndex = -1;

    for (int i = 0; i < _launcherSections.length; i++) {
      final section = _launcherSections[i];
      if (section is Category) {
        final name = section.name.toLowerCase();
        if (name == "tv apps" || name == "tv applications") {
          tvAppsIndex = i;
        } else if (name == "non-tv apps" || name == "non-tv applications") {
          nonTvAppsIndex = i;
        }
      }
    }

    if (tvAppsIndex != -1 &&
        nonTvAppsIndex != -1 &&
        tvAppsIndex > nonTvAppsIndex) {
      final tvAppsSection = _launcherSections.removeAt(tvAppsIndex);
      _launcherSections.insert(nonTvAppsIndex, tvAppsSection);
      await persistSectionsOrder();
      notifyListeners();
    }

    await prefs.setBool(migrationKey, true);
  }

  /// One-time migration applying the current layout defaults to existing
  /// categories: Favorites is a row of height 140; every other category is
  /// a row of height 100 (2026-11-16 用户缺省值规则).
  Future<void> _applyCategoryLayoutDefaults() async {
    final prefs = await _prefsAsync;
    // v2：140/100 缺省值；v1 是 140/110，已跑过的设备需用新 key 重跑。
    const migrationKey = "category_layout_defaults_v2";
    if (prefs.getBool(migrationKey) == true) {
      return;
    }

    for (final section in List<LauncherSection>.from(_launcherSections)) {
      if (section is Category) {
        final rowHeight = section.name == 'Favorites' ? 140 : 100;
        if (section.type != CategoryType.row || section.rowHeight != rowHeight) {
          await updateCategory(section.id, section.name, section.sort,
              CategoryType.row, section.columnsCount, rowHeight,
              shouldNotifyListeners: false);
        }
      }
    }

    notifyListeners();
    await prefs.setBool(migrationKey, true);
  }

  /// Ensures that the "Favorites" section is placed above all other sections.
  /// Favorites is displayed as the top row of the launcher.
  Future<void> _ensureFavoritesSectionOnTop() async {
    final prefs = await _prefsAsync;
    const migrationKey = "favorites_section_on_top_v1";
    if (prefs.getBool(migrationKey) == true) {
      return;
    }

    for (int i = 0; i < _launcherSections.length; i++) {
      final section = _launcherSections[i];
      if (section is Category && section.name == 'Favorites') {
        if (i != 0) {
          final favoritesSection = _launcherSections.removeAt(i);
          _launcherSections.insert(0, favoritesSection);
          await persistSectionsOrder();
          notifyListeners();
        }
        break;
      }
    }

    await prefs.setBool(migrationKey, true);
  }

  Future<void> refreshState() => _refreshState(shouldNotifyListeners: true);

  Future<void> _refreshState({bool shouldNotifyListeners = true}) async {
    Future<List<App>> appsFromDatabaseFuture = _database.getApplications();
    Future<List<AppCategory>> appsCategoriesFuture =
        _database.getAppsCategories();
    Future<List<Category>> categoriesFuture = _database.getCategories();
    Future<List<LauncherSpacer>> spacersFuture = _database.getLauncherSpacers();
    List<Map<dynamic, dynamic>> appsFromSystem =
        await _fLauncherChannel.getApplications();
    Iterable<MapEntry<String, (Map, AppsCompanion)>> appEntries =
        appsFromSystem.map((appFromSystem) => new MapEntry(
            appFromSystem['packageName'],
            (appFromSystem, _buildAppCompanion(appFromSystem))));
    Map<String, (Map, AppsCompanion)> appsFromSystemByPackageName =
        Map.fromEntries(appEntries);

    List<App> appsFromDatabaseBefore = await appsFromDatabaseFuture;
    final Set<String> knownPackageNames =
        appsFromDatabaseBefore.map((a) => a.packageName).toSet();

    final List<String> uninstalledPackageNames = knownPackageNames
        .where((pkg) => !appsFromSystemByPackageName.containsKey(pkg))
        .toList();
    if (uninstalledPackageNames.isNotEmpty) {
      await _database.deleteApps(uninstalledPackageNames);
    }

    await _database.transaction(() async {
      await _database.persistApps(
          appsFromSystemByPackageName.values.map((record) => record.$2));
    });

    appsFromDatabaseFuture = _database.getApplications();

    await Future.wait([
      appsFromDatabaseFuture,
      appsCategoriesFuture,
      categoriesFuture,
      spacersFuture
    ]);

    List<App> appsFromDatabase = await appsFromDatabaseFuture;
    List<AppCategory> appsCategories = await appsCategoriesFuture;
    List<Category> categories = await categoriesFuture;
    List<LauncherSpacer> spacers = await spacersFuture;

    _categoriesById = Map.fromEntries(
        categories.map((category) => MapEntry(category.id, category)));
    _invalidateCategoryCache();
    _applications = Map.fromEntries(appsFromDatabase
        .where((application) =>
            appsFromSystemByPackageName.containsKey(application.packageName))
        .map((application) => MapEntry(application.packageName, application)));

    _launcherSections.clear();
    _launcherSections.addAll(categories);
    _launcherSections.addAll(spacers);
    _launcherSections.sort((ls0, ls1) => ls0.order.compareTo(ls1.order));

    Map<String, List<AppCategory>> appsCategoriesByPackage = {};
    if (appsCategories.isNotEmpty) {
      for (AppCategory appCategory in appsCategories) {
        (appsCategoriesByPackage[appCategory.appPackageName] ??= [])
            .add(appCategory);
      }
    }

    final List<App> newAppsToCategorize = [];

    for (App application in _applications.values) {
      Map? applicationFromSystem =
          appsFromSystemByPackageName[application.packageName]?.$1;

      if (applicationFromSystem != null) {
        if (applicationFromSystem.containsKey('action')) {
          application.action = applicationFromSystem['action'];
        }
        if (applicationFromSystem.containsKey('sideloaded')) {
          application.sideloaded = applicationFromSystem['sideloaded'];
        }
      }

      if (_categoriesById.isNotEmpty) {
        List<AppCategory>? currentApplicationCategories =
            appsCategoriesByPackage[application.packageName];

        if (currentApplicationCategories != null) {
          for (AppCategory appCategory in currentApplicationCategories) {
            final category = _categoriesById[appCategory.categoryId];
            if (category != null) {
              application.categoryOrders[category.id] = appCategory.order;
              if (!application.hidden) {
                category.applications.add(application);
              }
            }
          }
        } else if (!knownPackageNames.contains(application.packageName)) {
          // This app was newly installed while the launcher was offline or rebooting.
          // Existing apps with zero categories were intentionally removed by the user.
          final shouldAutoAdd = _settingsService?.autoAddNewApps ?? true;
          if (shouldAutoAdd) {
            newAppsToCategorize.add(application);
          }
        }
      }
    }

    if (newAppsToCategorize.isNotEmpty) {
      await _assignCategoriesForNewApps(newAppsToCategorize);
    }

    for (Category category in _categoriesById.values) {
      sortCategory(category);
    }

    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  void sortCategory(Category category) {
    if (category.sort == CategorySort.alphabetical) {
      category.applications
          .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else if (category.sort == CategorySort.lastUsed) {
      category.applications.sort((a, b) {
        final aTime =
            a.lastLaunchedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime =
            b.lastLaunchedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime); // Descending (newest first)
      });
    } else {
      category.applications.sort((a, b) {
        final aOrder = a.categoryOrders[category.id] ?? double.infinity;
        final bOrder = b.categoryOrders[category.id] ?? double.infinity;
        if (aOrder == bOrder) {
          return a.packageName.compareTo(b.packageName);
        }
        return aOrder.compareTo(bOrder);
      });
    }
  }

  /// Assigns persisted category membership and manual order for newly installed apps
  /// that are missing AppsCategories rows.
  Future<void> _assignCategoriesForNewApps(Iterable<App> newApps) async {
    if (newApps.isEmpty || _categoriesById.isEmpty) {
      return;
    }

    final Map<int, List<App>> appsByCategoryId = {};
    for (final app in newApps) {
      final targetCategory =
          await _findTargetCategoryForNewApp(app.sideloaded);
      (appsByCategoryId[targetCategory.id] ??= []).add(app);
    }

    final List<AppsCategoriesCompanion> batch = [];
    for (final entry in appsByCategoryId.entries) {
      final category = _categoriesById[entry.key];
      if (category == null) {
        continue;
      }

      final sortedApps = List<App>.from(entry.value)
        ..sort((a, b) => a.packageName.compareTo(b.packageName));
      int nextOrder = await _database.nextAppCategoryOrder(category.id) ?? 0;

      for (final app in sortedApps) {
        batch.add(AppsCategoriesCompanion.insert(
          categoryId: category.id,
          appPackageName: app.packageName,
          order: nextOrder,
        ));
        app.categoryOrders[category.id] = nextOrder;
        if (!app.hidden) {
          category.applications.add(app);
        }
        nextOrder++;
      }
    }

    if (batch.isNotEmpty) {
      await _database.insertAppsCategories(batch);
    }
  }

  /// Finds the appropriate category for a newly installed app.
  /// Returns "TV Apps" for TV apps, "Non-TV Apps" for sideloaded apps,
  /// or falls back to first non-Favorites category if defaults don't exist.
  // 2026-11-18 用户要求：自动归类支持中文类名——"电视应用"="TV apps"（普通应用）、
  // "非电视应用"="Non-TV Apps"（侧载应用）。两个都不存在时自动创建对应分类，
  // 保证新应用缺省落在这两个分类之一（不再落到任意首个分类）。
  Future<Category> _findTargetCategoryForNewApp(bool isSideloaded) async {
    final aliases = isSideloaded
        ? ['non-tv apps', 'non tv apps', '非电视应用']
        : ['tv apps', '电视应用'];

    if (_categoriesById.isEmpty) {
      return _createTargetCategoryForNewApp(isSideloaded);
    }

    if (_categoriesByNameCache == null) {
      _categoriesByNameCache = {};
      for (var c in _categoriesById.values) {
        _categoriesByNameCache!.putIfAbsent(c.name.toLowerCase(), () => c);
      }
    }

    for (final alias in aliases) {
      final category = _categoriesByNameCache![alias];
      if (category != null) return category;
    }
    return _createTargetCategoryForNewApp(isSideloaded);
  }

  Future<Category> _createTargetCategoryForNewApp(bool isSideloaded) async {
    final name = isSideloaded ? '非电视应用' : '电视应用';
    final newId = await addCategory(name,
        shouldNotifyListeners: false,
        rowHeight: isSideloaded ? 100 : Category.RowHeight);
    final created = _categoriesById[newId];
    if (created != null) return created;
    // 并发/异常导致创建失败时退而求其次：首个非收藏分类
    return _categoriesById.values.firstWhere(
      (c) => c.name.toLowerCase() != 'favorites',
      orElse: () => _categoriesById.values.first,
    );
  }

  Future<Uint8List> getAppBanner(String packageName) async {
    if (_bannerCache.containsKey(packageName)) {
      return _bannerCache[packageName]!;
    }

    try {
      final prefs = await _prefsAsync;
      final customBannerPath = prefs.getString('custom_banner_$packageName');
      if (customBannerPath != null) {
        final file = File(customBannerPath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          _bannerCache[packageName] = bytes;
          return bytes;
        }
      }
    } on FileSystemException {
      // File was deleted between check and read - clear stale reference
      final prefs = await _prefsAsync;
      await prefs.remove('custom_banner_$packageName');
    } catch (_) {
      // Ignore other errors reading custom banner
    }

    // 磁盘缓存 + 负结果标记：冷启动零 channel 调用
    // 本应用自身除外：升级后必须立即反映新 banner，否则旧图被磁盘缓存钉死。
    if (!await _isSelfPackage(packageName)) {
      try {
        final docDir = await getApplicationDocumentsDirectory();
        final cached = await _readDiskImage('cached_banner_', packageName, docDir);
        if (cached != null && cached.isNotEmpty) {
          _bannerCache[packageName] = cached;
          return cached;
        }
        final noBanner = await _readDiskImage('no_banner_', packageName, docDir);
        if (noBanner != null) return Uint8List(0);
      } catch (_) {}
    }

    final bytes = await _fLauncherChannel.getApplicationBanner(packageName);
    if (bytes.isNotEmpty) {
      _bannerCache[packageName] = bytes;
      _writeDiskImage('cached_banner_', packageName, bytes);
    } else {
      // 负结果也落盘：冷启动不再为无 banner 应用逐个走 platform channel
      _writeDiskImage('no_banner_', packageName, Uint8List(0));
    }
    return bytes;
  }

  /// 冷启动预热：从磁盘缓存重建全部成品记录（banner / 合成 banner / icon
  /// 字节）。首个构建帧 peekAppImage 即命中，应用页零 spinner。
  Future<void> _warmImageRecordsFromDisk() async {
    final visibleApps =
        _applications.values.where((app) => !app.hidden).toList();
    if (visibleApps.isEmpty) return;
    try {
      final docDir = await getApplicationDocumentsDirectory();
      await Future.wait(visibleApps.map((app) async {
        final pkg = app.packageName;
        if (_appImageCache.containsKey(pkg)) return;
        // 本应用自身：磁盘缓存可能是旧资源（升级不失效），跳过预热，
        // 走正常 channel 拉取最新 icon/banner。
        if (await _isSelfPackage(pkg)) return;
        final banner = await _readDiskImage('cached_banner_', pkg, docDir);
        if (banner != null && banner.isNotEmpty) {
          _bannerCache[pkg] = banner;
          _appImageCache[pkg] = (
            AppImageType.Banner,
            ResizeImage(MemoryImage(banner),
                width: 960, policy: ResizeImagePolicy.fit)
                as ImageProvider,
            null,
          );
          return;
        }
        final synth = await _readDiskImage('synth_banner_', pkg, docDir);
        if (synth != null && synth.isNotEmpty) {
          _synthesizedBannerCache[pkg] = synth;
          _appImageCache[pkg] = (
            AppImageType.Banner,
            ResizeImage(MemoryImage(synth),
                width: 960, policy: ResizeImagePolicy.fit)
                as ImageProvider,
            null,
          );
          return;
        }
        // icon 字节入内存缓存（成品 record 由异步路径合成）
        final icon = await _readDiskImage('cached_icon_', pkg, docDir);
        if (icon != null && icon.isNotEmpty) {
          _iconCache[pkg] = icon;
        }
      }));
    } catch (_) {
      // 磁盘预热失败不阻塞启动，回退异步加载
    }
  }

  Future<void> setCustomAppBanner(String packageName, String imagePath) async {
    final prefs = await _prefsAsync;
    await prefs.setString('custom_banner_$packageName', imagePath);
    _bannerCache.remove(packageName);
    _appImageCache.remove(packageName);
    _dropSynthesizedBanner(packageName);
    onAppImageInvalidated?.call(packageName);
    notifyListeners();
  }

  Future<void> removeCustomAppBanner(String packageName) async {
    final prefs = await _prefsAsync;
    final customBannerPath = prefs.getString('custom_banner_$packageName');
    if (customBannerPath != null) {
      try {
        await File(customBannerPath).delete();
      } catch (_) {
        // Ignore file deletion errors
      }
    }
    await prefs.remove('custom_banner_$packageName');
    _bannerCache.remove(packageName);
    _appImageCache.remove(packageName);
    _dropSynthesizedBanner(packageName);
    onAppImageInvalidated?.call(packageName);
    notifyListeners();
  }

  Future<bool> hasCustomBanner(String packageName) async {
    final prefs = await _prefsAsync;
    return prefs.containsKey('custom_banner_$packageName');
  }

  App? getApp(String packageName) => _applications[packageName];

  /// 同步命中成品缓存（切页重建首帧用，避免 FutureBuilder 先落一帧 loading）。
  (AppImageType, ImageProvider, Color?)? peekAppImage(String packageName) =>
      _appImageCache[packageName];

  /// 成品加载：banner 优先，无 banner 走图标+主色提取。结果按包名缓存，
  /// 图标字节缓存命中时也复用同一份 ImageProvider，不再重复解码。
  Future<(AppImageType, ImageProvider, Color?)> getAppImage(String packageName) async {
    final cached = _appImageCache[packageName];
    if (cached != null) return cached;

    Uint8List bytes = await getAppBanner(packageName);
    AppImageType type = AppImageType.Banner;
    Color? background;

    if (bytes.isEmpty) {
      final iconBytes = await getAppIcon(packageName);
      background = await _extractIconBackground(iconBytes);
      // 优先用合成位图（一次性 Canvas 绘制 + 双缓存），显示走 banner 单图路径。
      final synthesized = await _loadOrComposeSynthesizedBanner(
          packageName, iconBytes, background ?? Colors.white);
      if (synthesized != null) {
        bytes = synthesized;
      } else {
        type = AppImageType.Icon;
        bytes = iconBytes;
      }
    }

    // ResizeImage 限制解码像素：banner 全尺寸解码一张 3.7MB，整页几十个图
    // 会把 128MB ImageCache 挤爆导致逐出重解码（切页图标"重载"根因之一）。
    final provider = ResizeImage(
      MemoryImage(bytes),
      width: type == AppImageType.Banner ? 960 : 256,
      policy: ResizeImagePolicy.fit,
    );
    final record = (type, provider as ImageProvider, background);
    _appImageCache[packageName] = record;
    return record;
  }

  /// 合成 banner：把图标画到主色底上，输出 banner 位图（对齐真 banner 的
  /// 16:9 比例）。只在首次显示/缓存失效时调用一次，结果双缓存。
  Future<Uint8List?> _composeSynthesizedBanner(
      Uint8List iconBytes, Color background) async {
    try {
      final codec = await ui.instantiateImageCodec(iconBytes);
      final frame = await codec.getNextFrame();
      final uiImage = frame.image;

      const w = 640, h = 360;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
          Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
          Paint()..color = background);
      // 图标居中、占高约 3/4（对齐当贝大图标风格）
      final dstH = h * 0.75;
      final dstW = dstH * uiImage.width / uiImage.height;
      canvas.drawImageRect(
        uiImage,
        Rect.fromLTWH(0, 0, uiImage.width.toDouble(), uiImage.height.toDouble()),
        Rect.fromLTWH((w - dstW) / 2, (h - dstH) / 2, dstW, dstH),
        Paint()..filterQuality = FilterQuality.medium,
      );
      uiImage.dispose();
      final picture = recorder.endRecording();
      final composed = await picture.toImage(w, h);
      final png =
          await composed.toByteData(format: ui.ImageByteFormat.png);
      composed.dispose();
      return png?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> _loadOrComposeSynthesizedBanner(
      String packageName, Uint8List iconBytes, Color background) async {
    // 1) 内存缓存
    final mem = _synthesizedBannerCache[packageName];
    if (mem != null) return mem;
    try {
      // 2) 磁盘缓存（重启后免重新合成）
      final docDir = await getApplicationDocumentsDirectory();
      final safePackageName =
          packageName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final file = File('${docDir.path}/synth_banner_$safePackageName.png');
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        if (bytes.isNotEmpty) {
          _synthesizedBannerCache[packageName] = bytes;
          return bytes;
        }
      }
      // 3) 现场合成并落盘
      final composed =
          await _composeSynthesizedBanner(iconBytes, background);
      if (composed == null || composed.isEmpty) return null;
      _synthesizedBannerCache[packageName] = composed;
      try {
        await file.writeAsBytes(composed);
      } catch (_) {
        // 写盘失败不阻塞，内存缓存已生效
      }
      return composed;
    } catch (_) {
      return null;
    }
  }

  static String _safePkg(String packageName) =>
      packageName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

  Future<Uint8List?> _readDiskImage(
      String prefix, String packageName, Directory docDir) async {
    final file = File('${docDir.path}/${prefix}${_safePkg(packageName)}.png');
    if (!await file.exists()) return null;
    try {
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeDiskImage(
      String prefix, String packageName, Uint8List bytes) async {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final file = File('${docDir.path}/${prefix}${_safePkg(packageName)}.png');
      await file.writeAsBytes(bytes, flush: false);
    } catch (_) {}
  }

  Future<void> _dropSynthesizedBanner(String packageName) async {
    _synthesizedBannerCache.remove(packageName);
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final safe = _safePkg(packageName);
      for (final prefix in [
        'synth_banner_',
        'cached_banner_',
        'no_banner_',
        'cached_icon_',
      ]) {
        final f = File('${docDir.path}/${prefix}$safe.png');
        if (await f.exists()) await f.delete();
      }
    } catch (_) {}
  }

  /// 当贝风格：取图标色块的主色铺满卡片（logo 浮在大色卡上）。
  /// 全 bbox 范围统计：白色弧线/箭头这类 logo 在中心区域占比可能很高，
  /// 只在中心采样会误判为「无主导色」（Speedtest 实证）；
  /// 全范围采样色块占比通常 60%+，logo 只占 10-20%。
  Future<Color?> _extractIconBackground(Uint8List bytes) async {
    try {
      if (bytes.isEmpty) return null;
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) {
        image.dispose();
        return Colors.white;
      }
      final pixels = byteData.buffer.asUint8List();
      final width = image.width;
      final height = image.height;
      const step = 2;

      // 第一遍：非透明内容 bounding box
      var minX = width, minY = height, maxX = -1, maxY = -1;
      for (int y = 0; y < height; y += step) {
        for (int x = 0; x < width; x += step) {
          if (pixels[(y * width + x) * 4 + 3] >= 200) {
            if (x < minX) minX = x;
            if (y < minY) minY = y;
            if (x > maxX) maxX = x;
            if (y > maxY) maxY = y;
          }
        }
      }
      if (maxX < 0) {
        image.dispose();
        return Colors.white;
      }

      // 第二遍：全 bbox 采样，量化聚簇 + 真实色值累加（避免量化色阶差）
      final counts = <int, int>{};
      final sumR = <int, int>{};
      final sumG = <int, int>{};
      final sumB = <int, int>{};
      var opaque = 0;
      for (int y = minY; y <= maxY; y += step) {
        for (int x = minX; x <= maxX; x += step) {
          final i = (y * width + x) * 4;
          if (pixels[i + 3] < 200) continue;
          opaque++;
          final r = pixels[i], g = pixels[i + 1], b = pixels[i + 2];
          final key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4);
          counts[key] = (counts[key] ?? 0) + 1;
          sumR[key] = (sumR[key] ?? 0) + r;
          sumG[key] = (sumG[key] ?? 0) + g;
          sumB[key] = (sumB[key] ?? 0) + b;
        }
      }
      image.dispose();

      if (opaque < 8) return Colors.white;

      var bestKey = -1;
      var bestCount = 0;
      counts.forEach((k, c) {
        if (c > bestCount) {
          bestCount = c;
          bestKey = k;
        }
      });

      // 无主导色（多色 logo 如 Chrome/彩虹渐变）→ 白底
      if (bestKey < 0 || bestCount / opaque < 0.40) return Colors.white;

      // 色彩一致性检查：若 ≥90% 像素都接近主色 → 图标是纯色块
      // （可能带渐变/挖空图案，挖空处透出同色卡底会隐身）→ 白底
      final avgR = (sumR[bestKey] ?? 0) ~/ bestCount;
      final avgG = (sumG[bestKey] ?? 0) ~/ bestCount;
      final avgB = (sumB[bestKey] ?? 0) ~/ bestCount;
      var coherent = 0;
      for (int y = minY; y <= maxY; y += step) {
        for (int x = minX; x <= maxX; x += step) {
          final i = (y * width + x) * 4;
          if (pixels[i + 3] < 200) continue;
          if ((pixels[i] - avgR).abs() < 50 && (pixels[i + 1] - avgG).abs() < 50 && (pixels[i + 2] - avgB).abs() < 50) {
            coherent++;
          }
        }
      }
      if (coherent / opaque >= 0.90) return Colors.white;

      // 用主导桶的真实平均色（消除量化误差造成的边缘色缝）
      return Color.fromARGB(255, avgR, avgG, avgB);
    } catch (_) {
      return Colors.white;
    }
  }

  Future<Uint8List> getAppIcon(String packageName) async {
    if (_iconCache.containsKey(packageName)) {
      return _iconCache[packageName]!;
    }
    try {
      if (!await _isSelfPackage(packageName)) {
        final docDir = await getApplicationDocumentsDirectory();
        final cached = await _readDiskImage('cached_icon_', packageName, docDir);
        if (cached != null && cached.isNotEmpty) {
          _iconCache[packageName] = cached;
          return cached;
        }
      }
    } catch (_) {}
    final bytes = await _fLauncherChannel.getApplicationIcon(packageName);
    if (bytes.isNotEmpty) {
      _iconCache[packageName] = bytes;
      _writeDiskImage('cached_icon_', packageName, bytes);
    }
    return bytes;
  }

  Future<void> launchApp(App app) async {
    app.lastLaunchedAt = DateTime.now();
    await _database.updateApp(app.packageName,
        AppsCompanion(lastLaunchedAt: Value(app.lastLaunchedAt)));
    // Re-sort "last used" categories immediately so the newly launched app
    // jumps to the front without requiring an app reload or restart.
    for (final category in _categoriesById.values) {
      if (category.sort == CategorySort.lastUsed &&
          category.applications
              .any((a) => a.packageName == app.packageName)) {
        sortCategory(category);
      }
    }
    notifyListeners();

    Future<void> future;
    if (app.action == null) {
      future = _fLauncherChannel.launchApp(app.packageName);
    } else {
      future = _fLauncherChannel.launchActivityFromAction(app.action!);
    }

    return future;
  }

  Future<void> openAppInfo(App app) =>
      _fLauncherChannel.openAppInfo(app.packageName);

  Future<void> uninstallApp(App app) =>
      _fLauncherChannel.uninstallApp(app.packageName);

  Future<void> openSettings() => _fLauncherChannel.openSettings();

  Future<void> openDevelopmentSettings() => _fLauncherChannel.openDevelopmentSettings();

  Future<bool> isDefaultLauncher() => _fLauncherChannel.isDefaultLauncher();

  Future<void> startAmbientMode() => _fLauncherChannel.startAmbientMode();

  Future<void> addToCategory(App app, Category category,
      {bool shouldNotifyListeners = true}) async {
    await addAllToCategory([app], category,
        shouldNotifyListeners: shouldNotifyListeners);
  }

  Future<void> addAllToCategory(Iterable<App> apps, Category category,
      {bool shouldNotifyListeners = true}) async {
    if (apps.isEmpty) return;

    final categoryFound = _categoriesById[category.id];
    if (categoryFound == null) return;

    int nextOrder = await _database.nextAppCategoryOrder(categoryFound.id) ?? 0;
    List<AppsCategoriesCompanion> batch = [];

    for (final app in apps) {
      batch.add(AppsCategoriesCompanion.insert(
        categoryId: categoryFound.id,
        appPackageName: app.packageName,
        order: nextOrder,
      ));
      app.categoryOrders[categoryFound.id] = nextOrder;
      categoryFound.applications.add(app);
      nextOrder++;
    }

    await _database.insertAppsCategories(batch);

    sortCategory(
        categoryFound); // also for new apps, which arrive without notify
    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  Future<void> removeFromCategory(App application, Category category) async {
    await _database.deleteAppCategory(category.id, application.packageName);
    final categoryFound = _categoriesById[category.id];
    if (categoryFound != null) {
      application.categoryOrders.remove(categoryFound.id);
      categoryFound.applications.remove(application);

      notifyListeners();
    }
  }

  /// Auto-populates a category based on its special name
  /// For TV Apps: adds all non-sideloaded apps
  /// For Non-TV Apps: adds all sideloaded apps
  Future<void> autoPopulateCategory(Category category) async {
    // Get the actual category from internal map
    if (!_categoriesById.containsKey(category.id)) {
      return;
    }
    Category actualCategory = _categoriesById[category.id]!;

    Iterable<App> appsToAdd;

    switch (actualCategory.name) {
      case 'TV Apps':
        appsToAdd =
            _applications.values.where((app) => !app.sideloaded && !app.hidden);
        break;
      case 'Non-TV Apps':
        appsToAdd =
            _applications.values.where((app) => app.sideloaded && !app.hidden);
        break;
      default:
        return; // Not a special category
    }

    await addAllToCategory(appsToAdd, actualCategory);
  }

  // === FAVORITES METHODS ===

  /// Gets the Favorites category, creating it if it doesn't exist
  Future<Category> getOrCreateFavoritesCategory() async {
    // Look for existing Favorites category
    Category? favorites = _categoriesById.values
        .firstWhereOrNull((category) => category.name == 'Favorites');

    if (favorites != null) {
      return favorites;
    }

    // Create Favorites category if it doesn't exist, at the top of the launcher
    int categoryId =
        await addCategory('Favorites', shouldNotifyListeners: false);
    moveSectionInMemory(_launcherSections.length - 1, 0);
    await persistSectionsOrder();
    return _categoriesById[categoryId]!;
  }

  /// Checks if an app is in the Favorites category
  bool isAppInFavorites(App app) {
    Category? favorites = _categoriesById.values
        .firstWhereOrNull((category) => category.name == 'Favorites');

    if (favorites == null) {
      return false;
    }

    return favorites.applications.any((a) => a.packageName == app.packageName);
  }

  /// Adds an app to Favorites
  Future<void> addToFavorites(App app) async {
    Category favorites = await getOrCreateFavoritesCategory();

    // Check if already in favorites
    if (!favorites.applications.any((a) => a.packageName == app.packageName)) {
      await addToCategory(app, favorites);
    }
  }

  /// Removes an app from Favorites
  Future<void> removeFromFavorites(App app) async {
    Category? favorites = _categoriesById.values
        .firstWhereOrNull((category) => category.name == 'Favorites');

    if (favorites != null) {
      await removeFromCategory(app, favorites);
    }
  }

  /// Toggles an app in/out of Favorites
  Future<void> toggleFavorite(App app) async {
    if (isAppInFavorites(app)) {
      await removeFromFavorites(app);
    } else {
      await addToFavorites(app);
    }
  }

  Future<void> saveApplicationOrderInCategory(Category category) async {
    if (!_categoriesById.containsKey(category.id)) {
      return;
    }

    Category categoryFound = _categoriesById[category.id]!;
    List<App> applications = categoryFound.applications;
    List<AppsCategoriesCompanion> orderedAppCategories = [];

    for (int i = 0; i < applications.length; ++i) {
      applications[i].categoryOrders[categoryFound.id] = i;
      orderedAppCategories.add(AppsCategoriesCompanion(
        categoryId: Value(categoryFound.id),
        appPackageName: Value(applications[i].packageName),
        order: Value(i),
      ));
    }
    await _database.replaceAppsCategories(orderedAppCategories);
    notifyListeners();
  }

  Future<void> moveAppToAdjacentCategory(
      App app, Category currentCategory, AxisDirection direction) async {
    int currentSectionIndex = _launcherSections.indexOf(currentCategory);
    if (currentSectionIndex == -1) {
      return;
    }

    Category? targetCategory;

    // Find next valid category (skip spacers)
    if (direction == AxisDirection.down) {
      for (int i = currentSectionIndex + 1; i < _launcherSections.length; i++) {
        if (_launcherSections[i] is Category) {
          targetCategory = _launcherSections[i] as Category;
          break;
        }
      }
    } else if (direction == AxisDirection.up) {
      for (int i = currentSectionIndex - 1; i >= 0; i--) {
        if (_launcherSections[i] is Category) {
          targetCategory = _launcherSections[i] as Category;
          break;
        }
      }
    }

    if (targetCategory == null) {
      return;
    }

    // Remove from current
    await removeFromCategory(app, currentCategory);

    // Add to target
    // DB Insert Logic
    // 1. Get current items in target
    List<App> targetApps = targetCategory.applications;

    // 2. Adjust local list
    if (direction == AxisDirection.down) {
      targetApps.insert(0, app); // Insert at top
    } else {
      targetApps.add(app); // Insert at bottom
    }

    int newIndex = direction == AxisDirection.down ? 0 : targetApps.length - 1;
    setPendingReorderFocus(app.packageName, targetCategory.id, newIndex);

    // 3. Update orders for all items in target category
    List<AppsCategoriesCompanion> orderedAppCategories = [];
    for (int i = 0; i < targetApps.length; ++i) {
      App a = targetApps[i];
      a.categoryOrders[targetCategory.id] = i; // Update local map
      orderedAppCategories.add(AppsCategoriesCompanion(
        categoryId: Value(targetCategory.id),
        appPackageName: Value(a.packageName),
        order: Value(i),
      ));
    }

    // 4. Batch DB update
    await _database.replaceAppsCategories(orderedAppCategories);

    notifyListeners();
  }

  void reorderApplication(Category category, int oldIndex, int newIndex) {
    if (!_categoriesById.containsKey(category.id)) {
      return;
    }
    Category categoryFound = _categoriesById[category.id]!;
    List<App> applications = categoryFound.applications;
    App application = applications.removeAt(oldIndex);
    applications.insert(newIndex, application);

    notifyListeners();
  }

  void cancelReorderApplication(Category category) {
    if (!_categoriesById.containsKey(category.id)) {
      return;
    }
    Category categoryFound = _categoriesById[category.id]!;
    sortCategory(categoryFound);
    notifyListeners();
  }

  Future<int> addCategory(String categoryName,
      {CategorySort sort = Category.Sort,
      CategoryType type = Category.Type,
      int columnsCount = Category.ColumnsCount,
      int rowHeight = Category.RowHeight,
      bool shouldNotifyListeners = true}) async {
    // Favorites is always a row on the home page.
    if (categoryName == 'Favorites') {
      type = CategoryType.row;
    }

    int order = _launcherSections.length;
    int newCategoryId = -1;

    try {
      newCategoryId = await _database.transaction(() async {
        int newCategoryId = await _database.insertCategory(
            CategoriesCompanion.insert(name: categoryName, order: order));
        return newCategoryId;
      });

      Category newCategory = Category(
          id: newCategoryId,
          name: categoryName,
          sort: sort,
          type: type,
          columnsCount: columnsCount,
          rowHeight: rowHeight,
          order: order);

      _categoriesById[newCategoryId] = newCategory;
      _invalidateCategoryCache();
      _launcherSections.add(newCategory);

      if (shouldNotifyListeners) {
        notifyListeners();
      }
    } catch (ex) {}

    return newCategoryId;
  }

  Future<void> updateCategory(int categoryId, String name, CategorySort sort,
      CategoryType type, int columnsCount, int rowHeight,
      {bool shouldNotifyListeners = true}) async {
    // Favorites is always a row on the home page.
    if (name == 'Favorites') {
      type = CategoryType.row;
    }

    Category? category = _categoriesById[categoryId];
    assert(category != null);

    await _database.updateCategory(
        categoryId,
        CategoriesCompanion(
            name: Value(name),
            sort: Value(sort),
            type: Value(type),
            columnsCount: Value(columnsCount),
            rowHeight: Value(rowHeight)));

    CategorySort oldSort = category!.sort;

    category.name = name;
    _invalidateCategoryCache();
    category.sort = sort;
    category.type = type;
    category.columnsCount = columnsCount;
    category.rowHeight = rowHeight;

    if (oldSort != sort) {
      sortCategory(category);
    }

    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  Future<void> addSpacer(int height) async {
    int order = launcherSections.length;
    int spacerId = await _database.insertSpacer(
        LauncherSpacersCompanion.insert(height: height, order: order));

    _launcherSections
        .add(LauncherSpacer(id: spacerId, height: height, order: order));

    notifyListeners();
  }

  Future<void> updateSpacerHeight(LauncherSpacer spacer, int height) async {
    await _database.updateSpacer(
        spacer.id, LauncherSpacersCompanion(height: Value(height)));

    spacer.height = height;
    notifyListeners();
  }

  Future<void> renameCategory(Category category, String categoryName) async {
    await _database.updateCategory(
        category.id, CategoriesCompanion(name: Value(categoryName)));

    final categoryFound = _categoriesById[category.id];
    if (categoryFound != null) {
      categoryFound.name = categoryName;
      _invalidateCategoryCache();
      notifyListeners();
    }
  }

  Future<void> deleteSection(int index) async {
    assert(index < _launcherSections.length);

    LauncherSection section = _launcherSections[index];
    if (section is Category) {
      final appsInCategory = List<App>.from(section.applications);
      for (final app in appsInCategory) {
        app.categoryOrders.remove(section.id);
      }

      final Map<Category, List<App>> fallbackGroups = {};
      for (final app in appsInCategory) {
        final hasOtherCategories = app.categoryOrders.keys
            .any((id) => id != section.id && _categoriesById.containsKey(id));
        if (!hasOtherCategories) {
          final targetCategory =
              await _findTargetCategoryForNewApp(app.sideloaded);
          if (targetCategory.id != section.id) {
            (fallbackGroups[targetCategory] ??= []).add(app);
          }
        }
      }

      for (final entry in fallbackGroups.entries) {
        await addAllToCategory(entry.value, entry.key,
            shouldNotifyListeners: false);
      }

      await _database.deleteCategory(section.id);
      _categoriesById.remove(section.id);
      _invalidateCategoryCache();
    } else {
      await _database.deleteSpacer(section.id);
    }

    _launcherSections.removeAt(index);

    notifyListeners();
  }

  void moveSectionInMemory(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= _launcherSections.length ||
        newIndex < 0 ||
        newIndex >= _launcherSections.length) return;

    final section = _launcherSections.removeAt(oldIndex);
    _launcherSections.insert(newIndex, section);
    notifyListeners();
  }

  Future<void> persistSectionsOrder() async {
    List<CategoriesCompanion> orderedCategories = [];
    List<LauncherSpacersCompanion> orderedSpacers = [];

    for (int i = 0; i < _launcherSections.length; ++i) {
      LauncherSection section = _launcherSections[i];
      // Update the order property on the object itself
      if (section is Category)
        section.order = i;
      else if (section is LauncherSpacer) section.order = i;

      if (section is Category) {
        orderedCategories
            .add(CategoriesCompanion(id: Value(section.id), order: Value(i)));
      } else {
        orderedSpacers.add(
            LauncherSpacersCompanion(id: Value(section.id), order: Value(i)));
      }
    }

    await Future.wait([
      _database.updateCategories(orderedCategories),
      _database.updateSpacers(orderedSpacers)
    ]);
  }

  Future<void> moveSection(int oldIndex, int newIndex) async {
    moveSectionInMemory(oldIndex, newIndex);
    await persistSectionsOrder();
  }

  Future<void> hideApplication(App application) async {
    await _database.updateApp(
        application.packageName, const AppsCompanion(hidden: Value(true)));

    final applicationFound = _applications[application.packageName];
    if (applicationFound != null) {
      applicationFound.hidden = true;

      for (int categoryId in applicationFound.categoryOrders.keys) {
        final category = _categoriesById[categoryId];
        if (category != null) {
          category.applications.removeWhere((application0) =>
              application0.packageName == application.packageName);
        }
      }

      notifyListeners();
    }
  }

  Future<void> showApplication(App application) async {
    await _database.updateApp(
        application.packageName, const AppsCompanion(hidden: Value(false)));

    final applicationFound = _applications[application.packageName];
    if (applicationFound != null) {
      applicationFound.hidden = false;

      for (int categoryId in application.categoryOrders.keys) {
        final category = _categoriesById[categoryId];
        if (category != null) {
          category.applications.add(application);
          sortCategory(category);
        }
      }

      notifyListeners();
    }
  }

  Future<void> setCategoryType(Category category, CategoryType type,
      {bool shouldNotifyListeners = true}) async {
    await _database.updateCategory(
        category.id, CategoriesCompanion(type: Value(type)));

    final categoryFound = _categoriesById[category.id];
    if (categoryFound != null) {
      categoryFound.type = type;

      if (shouldNotifyListeners) {
        notifyListeners();
      }
    }
  }

  Future<void> setCategorySort(Category category, CategorySort sort) async {
    await _database.updateCategory(
        category.id, CategoriesCompanion(sort: Value(sort)));
    final categoryFound = _categoriesById[category.id];
    if (categoryFound != null) {
      categoryFound.sort = sort;
      sortCategory(categoryFound);

      notifyListeners();
    }
  }

  Future<void> setCategoryColumnsCount(
      Category category, int columnsCount) async {
    await _database.updateCategory(
        category.id, CategoriesCompanion(columnsCount: Value(columnsCount)));

    final categoryFound = _categoriesById[category.id];
    if (categoryFound != null) {
      categoryFound.columnsCount = columnsCount;

      notifyListeners();
    }
  }

  Future<void> setCategoryRowHeight(Category category, int rowHeight) async {
    await _database.updateCategory(
        category.id, CategoriesCompanion(rowHeight: Value(rowHeight)));

    final categoryFound = _categoriesById[category.id];
    if (categoryFound != null) {
      categoryFound.rowHeight = rowHeight;
      notifyListeners();
    }
  }
}
