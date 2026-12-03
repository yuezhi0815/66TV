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
/// 参考前端 Gitee.java 实现：列 shelltv/66TV 仓库 wallpaper/ 目录生成
/// 壁纸分类（每级子目录=一个类别）；应用池列 shelltv/apks 仓库 release
/// tag=all 的附件（apk=应用本体、同名 png=应用图标）。
///
/// 同步策略（用户 2026-12-03 要求）：启动即同步一次，之后每 1 小时
/// 刷新一次；任何一次失败都保留旧数据/旧缓存，界面不受影响。
class BuiltinPoolsService extends ChangeNotifier {
  // ---- Gitee 常量（与前端 leo.tvbox.util.Constants 一致） ----
  static const String gitee = "https://gitee.com";
  static const String apiPrefix = "$gitee/api/v5/repos";
  static const String owner = "shelltv";
  static const String wallpaperRepo = "66TV";
  static const String wallpaperRepoPath = "wallpaper";
  static const String apksRepo = "apks";
  static const String apksTag = "all";

  // 壁纸包生成在前端 server.py / Gitee.java 中按仓库路径走 DateToken.md5()
  // 签名，APK 侧无法复现 → 用 raw 直链（公开仓库，无需鉴权）。
  static const String _rawPrefix = "https://gitee.com/shelltv/66TV/raw/main/wallpaper";

  static const Duration _refreshInterval = Duration(hours: 1);
  static const Duration _httpTimeout = Duration(seconds: 15);

  static const String _wpCacheKey = "builtin_wp_cache_v1";
  static const String _appCacheKey = "builtin_app_cache_v1";

  // 壁纸缓存结构版本：结构变 → bump，旧缓存自动作废重建。
  static const int _wpCacheVersion = 1;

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

  /// 列 wallpaperRepo 顶层子目录为类别，递归收集其下所有图片文件
  /// （jpg/jpeg/png/webp，子目录不单独成类，仅作为类别内图片）。
  Future<Map<String, List<String>>> _fetchWallpapers() async {
    final dirs = await _listRepoTree(wallpaperRepo, wallpaperRepoPath);
    final result = <String, List<String>>{};
    for (final dir in dirs) {
      final files = await _listRepoTree(wallpaperRepo, "$wallpaperRepoPath/$dir");
      final images = files
          .where((f) => _isImageFile(f))
          .map((f) => "$_rawPrefix/$dir/${_escapePathSegment(f)}")
          .toList();
      if (images.isNotEmpty) result[dir] = images;
    }
    return result;
  }

  // ==================== 应用池 ====================

  Future<List<BuiltinAppItem>> _fetchApps() async {
    final uri = Uri.parse("$apiPrefix/$owner/$apksRepo/releases/tags/$apksTag");
    final decoded = await _getJson(uri);
    final rawAssets = decoded["assets"];
    if (rawAssets is! List) return const [];

    final byBase = <String, Map<String, String>>{};
    for (final a in rawAssets) {
      if (a is! Map) continue;
      final name = a["name"]?.toString() ?? "";
      final url = a["browser_download_url"]?.toString() ?? "";
      if (name.isEmpty || url.isEmpty) continue;
      if (name.endsWith(".md5") || name.endsWith(".txt")) continue;
      final lower = name.toLowerCase();
      // apk：去 .apk 后缀即 base。
      // 图标：{base}_{AppName}.png —— base 与下划线之间用最长前缀匹配
      // （base 本身可能含下划线，不能用 split('_').first）。
      if (lower.endsWith(".apk")) {
        final base = name.substring(0, name.length - 4);
        byBase.putIfAbsent(base, () => {})["apk"] = url;
      } else if (lower.endsWith(".png")) {
        final stem = name.substring(0, name.length - 4);
        String? bestBase;
        for (final b in byBase.keys) {
          if (stem.startsWith(b) &&
              (bestBase == null || b.length > bestBase.length)) {
            bestBase = b;
          }
        }
        // 图标先于 apk 出现时暂存到一个占位 base，apk 到了再归位
        // （icons 顺序不保证）。
        final target = bestBase ?? stem;
        byBase.putIfAbsent(target, () => {})["icon"] = url;
      }
    }

    // 图标占位 base（前缀）与实际 apk base 不一致时归位：
    // 如图标 "a_B.png" 占位 base="a_B"，apk "a.apk" base="a"。
    final icons = <String, String>{};
    byBase.removeWhere((base, e) {
      if (e["apk"] == null && e["icon"] != null) {
        icons[base] = e["icon"]!;
        return true;
      }
      return false;
    });
    icons.forEach((iconBase, iconUrl) {
      String? best;
      for (final b in byBase.keys) {
        if (iconBase.startsWith(b) &&
            (best == null || b.length > best.length)) {
          best = b;
        }
      }
      final hit = best;
      if (hit != null && byBase[hit]?["icon"] == null) {
        byBase[hit]!["icon"] = iconUrl;
      }
    });

    final items = <BuiltinAppItem>[];
    byBase.forEach((base, e) {
      final apk = e["apk"];
      if (apk == null || apk.isEmpty) return;
      var icon = e["icon"] ?? "";
      if (icon.isNotEmpty) icon = icon.replaceAll("%20", " ");
      items.add(BuiltinAppItem(
        name: "$base.apk",
        appName: base,
        iconUrl: icon,
        downloadUrl: apk,
      ));
    });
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
      final results = await Future.wait([
        _fetchWallpapers(),
        _fetchApps(),
      ]);
      final cats = results[0] as Map<String, List<String>>;
      final apps = results[1] as List<BuiltinAppItem>;
      if (cats.isNotEmpty) _categories = cats;
      if (apps.isNotEmpty) _apps = apps;
      _appsCacheDir = await _appsCacheDirectory();
      unawaited(_saveCache());
      debugPrint("BuiltinPoolsService.sync ok: "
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

  /// 列仓库某路径下的直接子项名（目录+文件）。
  Future<List<String>> _listRepoTree(String repo, String path) async {
    final uri = Uri.parse(
        "$apiPrefix/$owner/$repo/contents/${path.split('/').map(_escapePathSegment).join('/')}");
    final decoded = await _getJsonList(uri);
    final dirs = decoded
        .map((e) => e["name"]?.toString() ?? "")
        .where((n) => n.isNotEmpty && !n.startsWith("."))
        .toList()
      ..sort();
    return dirs;
  }

  /// GET JSON list。
  Future<List<dynamic>> _getJsonList(Uri uri) async {
    final parsed = await _getJsonRaw(uri);
    if (parsed is List) return parsed;
    throw StateError("unexpected JSON list for $uri");
  }

  /// GET JSON object。
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final parsed = await _getJsonRaw(uri);
    if (parsed is Map<String, dynamic>) return parsed;
    throw StateError("unexpected JSON object for $uri");
  }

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

  static String _escapePathSegment(String seg) =>
      seg.split("/").map(Uri.encodeComponent).join("/");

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
