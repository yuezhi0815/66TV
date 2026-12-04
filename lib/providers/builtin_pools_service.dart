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

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 内置「壁纸池」数据（2026-12-03 起由 APK 自带，不再依赖前端服务器）。
///
/// 参考前端 Gitee.java 实现；2026-12-04 改为直接拉取静态清单：
/// - 壁纸：shelltv/66TV 仓库 main 分支 wallpaper.json（[{category, files:[{name,url}]}]）
/// - 应用：shelltv/apks 仓库 master 分支 apk.json（[{appName,name,icon,url}]）
/// 静态清单走 raw 下载，不受 Gitee v5 API 限流影响。
///
/// 同步策略（用户 2026-12-03 要求）：启动即同步一次，之后每 1 小时
/// 刷新一次；任何一次失败都保留旧数据/旧缓存，界面不受影响。
class BuiltinPoolsService extends ChangeNotifier {
  // ---- Gitee 常量 ----
  static const String gitee = "https://gitee.com";
  static const String wallpaperRepo = "66TV";
  static const String apksRepo = "apks";

  // ---- 静态清单 URL（2026-12-04 起，替代 v3 tree / v5 API，避免限流 403） ----
  static const String wallpaperManifestUrl =
      "$gitee/shelltv/$wallpaperRepo/raw/main/wallpaper.json";
  static const String apksManifestUrl =
      "$gitee/shelltv/$apksRepo/raw/master/apk.json";  static const Duration _refreshInterval = Duration(hours: 1);
  static const Duration _httpTimeout = Duration(seconds: 15);

  static const String _wpCacheKey = "builtin_wp_cache_v1";
  static const String _appCacheKey = "builtin_app_cache_v1";

  // 壁纸缓存结构版本：结构变 → bump，旧缓存自动作废重建。
  static const int _wpCacheVersion = 2;

  bool _loading = false;
  String? _error;

  /// 类别名 → 图片 URL 列表（保持仓库目录顺序）。
  Map<String, List<String>> _categories = const {};

  /// 应用池条目。
  List<BuiltinAppItem> _apps = const [];

  /// 磁盘上的应用池缓存（UI 据此下载安装，路径随时有效）。
  Directory? _appsCacheDir;

  Timer? _refreshTimer;

  bool get loading => _loading;
  String? get error => _error;
  List<String> get categoryNames => _categories.keys.toList(growable: false);
  List<String> itemsFor(String category) => _categories[category] ?? const [];
  List<BuiltinAppItem> get apps => _apps;
  Directory? get appsCacheDir => _appsCacheDir;

  BuiltinPoolsService() {
    unawaited(_init());
  }

  Future<void> _init() async {
    await _loadCache();
    // 启动即后台同步；失败不清缓存。
    await sync();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) => unawaited(sync()));
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  // ==================== 壁纸池 ====================

  /// 拉取 wallpaper.json：[{category, files:[{name,url}]}]，
  /// 每个分类下过滤图片文件。
  Future<Map<String, List<String>>> _fetchWallpapers() async {
    final uri = Uri.parse(wallpaperManifestUrl);
    final decoded = await _getJsonRaw(uri);
    if (decoded is! List) {
      throw StateError("unexpected wallpaper.json format for $uri");
    }
    final result = <String, List<String>>{};
    for (final group in decoded) {
      if (group is! Map) continue;
      final cat = group["category"]?.toString() ?? "";
      if (cat.isEmpty) continue;
      final files = group["files"];
      if (files is! List) continue;
      final images = <String>[];
      for (final f in files) {
        if (f is! Map) continue;
        final name = f["name"]?.toString() ?? "";
        final url = f["url"]?.toString() ?? "";
        if (url.isEmpty || !_isImageFile(name)) continue;
        images.add(url);
      }
      if (images.isNotEmpty) result[cat] = images;
    }
    return result;
  }

  // ==================== 应用池 ====================

  Future<List<BuiltinAppItem>> _fetchApps() async {
    final uri = Uri.parse(apksManifestUrl);
    final decoded = await _getJsonRaw(uri);
    if (decoded is! List) {
      throw StateError("unexpected apk.json format for $uri");
    }
    final items = <BuiltinAppItem>[];
    for (final e in decoded) {
      if (e is! Map) continue;
      final url = e["url"]?.toString() ?? "";
      if (url.isEmpty) continue;
      var icon = e["icon"]?.toString() ?? "";
      if (icon.isNotEmpty) icon = icon.replaceAll("%20", " ");
      final fileName = e["name"]?.toString() ?? "";
      final appName = e["appName"]?.toString() ?? "";
      items.add(BuiltinAppItem(
        name: fileName.isNotEmpty ? fileName : "app.apk",
        appName: appName.isNotEmpty ? appName : fileName,
        iconUrl: icon,
        downloadUrl: url,
      ));
    }
    items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return items;
  }

  // ==================== 缓存 ====================

  Future<void> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final wpRaw = prefs.getString(_wpCacheKey);
      if (wpRaw != null) {
        final decoded = jsonDecode(wpRaw);
        if (decoded is Map && decoded["v"] == _wpCacheVersion && decoded["c"] is List) {
          final cats = <String, List<String>>{};
          for (final g in decoded["c"]) {
            if (g is! Map) continue;
            final name = g["name"]?.toString() ?? "";
            final urls = g["urls"];
            if (name.isEmpty || urls is! List) continue;
            cats[name] = urls.map((u) => u.toString()).toList();
          }
          if (cats.isNotEmpty) {
            _categories = cats;
            notifyListeners();
          }
        }
      }
    } catch (_) {}
    try {
      final appRaw = prefs.getString(_appCacheKey);
      if (appRaw != null) {
        final decoded = jsonDecode(appRaw);
        if (decoded is List) {
          final items = decoded
              .map((e) => BuiltinAppItem.fromJson(e))
              .whereType<BuiltinAppItem>()
              .toList();
          if (items.isNotEmpty) {
            _apps = items;
            notifyListeners();
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_wpCacheKey, jsonEncode({
        "v": _wpCacheVersion,
        "c": _categories.entries
            .map((e) => {"name": e.key, "urls": e.value})
            .toList(),
      }));
      await prefs.setString(_appCacheKey,
          jsonEncode(_apps.map((a) => a.toJson()).toList()));
    } catch (_) {}
  }

  // ==================== 同步入口 ====================

  Future<void> sync() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      // 壁纸与应用池各自独立：任一失败不影响另一方（v5 应用池 403 不应拖累 v3 壁纸）。
      Map<String, List<String>>? cats;
      List<BuiltinAppItem>? apps;
      try {
        cats = await _fetchWallpapers();
      } catch (e) {
        debugPrint("BuiltinPoolsService.sync wallpaper error: $e");
      }
      try {
        apps = await _fetchApps();
      } catch (e) {
        debugPrint("BuiltinPoolsService.sync apps error: $e");
      }
      if (cats != null && cats.isNotEmpty) _categories = cats;
      if (apps != null && apps.isNotEmpty) _apps = apps;
      _appsCacheDir = await _appsCacheDirectory();
      unawaited(_saveCache());
      debugPrint("BuiltinPoolsService.sync done: "
          "categories=${_categories.length} apps=${_apps.length}");
    } catch (e) {
      // 失败保留旧数据。
      _error = e.toString();
      debugPrint("BuiltinPoolsService.sync error: $_error");
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ==================== HTTP 工具 ====================

  Future<Object?> _getJsonRaw(Uri uri) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, "application/json");
      final response = await request.close().timeout(_httpTimeout);
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode != 200) {
        throw StateError("HTTP ${response.statusCode} for $uri: "
            "${body.length > 200 ? body.substring(0, 200) : body}");
      }
      return jsonDecode(body);
    } finally {
      client.close();
    }
  }

  // ==================== 工具 ====================

  static bool _isImageFile(String name) {
    final lower = name.toLowerCase();
    return lower.endsWith(".jpg") ||
        lower.endsWith(".jpeg") ||
        lower.endsWith(".png") ||
        lower.endsWith(".webp");
  }

  /// 应用池下载目录（supportDir/apks_cache）：缓存目录系统可能随时回收，
  /// 放应用私有目录可靠。
  static Future<Directory> get appsCacheDirFuture => _appsCacheDirectory();

  static Future<Directory> _appsCacheDirectory() async {
    final filesDir = await _filesDirectory();
    final dir = Directory("${filesDir.path}/apks_cache");
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<Directory> _filesDirectory() => getApplicationSupportDirectory();
}

/// 应用池条目。
class BuiltinAppItem {
  /// 文件名（下载到本地的文件名）。
  final String name;
  final String appName;
  final String iconUrl;
  final String downloadUrl;

  const BuiltinAppItem({
    required this.name,
    required this.appName,
    required this.iconUrl,
    required this.downloadUrl,
  });

  Map<String, dynamic> toJson() =>
      {"n": name, "a": appName, "i": iconUrl, "u": downloadUrl};

  static BuiltinAppItem? fromJson(Object? o) {
    if (o is! Map) return null;
    final url = o["u"]?.toString() ?? "";
    if (url.isEmpty) return null;
    return BuiltinAppItem(
      name: o["n"]?.toString() ?? "",
      appName: o["a"]?.toString() ?? "",
      iconUrl: o["i"]?.toString() ?? "",
      downloadUrl: url,
    );
  }
}
