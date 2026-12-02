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

import 'package:flauncher/flauncher_channel.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 「背景色」远程壁纸列表中的一项。
class RemoteBackgroundItem {
  final String thumbnailUrl;
  final String url;
  final String name;

  const RemoteBackgroundItem({
    required this.thumbnailUrl,
    required this.url,
    required this.name,
  });

  Map<String, dynamic> toJson() => {"t": thumbnailUrl, "u": url, "n": name};

  static RemoteBackgroundItem? fromJson(Object? o) {
    if (o is! Map) return null;
    final url = poolUrl(o["u"]?.toString() ?? "");
    if (url.isEmpty) return null;
    return RemoteBackgroundItem(
      thumbnailUrl: o["t"]?.toString() ?? url,
      url: url,
      name: o["n"]?.toString() ?? "",
    );
  }

  /// 图池地址规整（2026-12-02）：服务器清单把 315 张图指向私有仓 shelltv/66TV
  /// （raw 全 403），回退到公开的 shelltv/ShellTV（master 分支，路径一致）。
  static String poolUrl(String url) {
    if (url.isEmpty) return url;
    const old66 = "gitee.com/shelltv/66TV/raw/main";
    const newShell = "gitee.com/shelltv/ShellTV/raw/master";
    if (url.contains(old66)) return url.replaceFirst(old66, newShell);
    return url;
  }
}

/// 主题页「背景色」数据源：拉取接口中 category == 背景色 的壁纸列表。
/// 请求头 id = Base64URL(设备ID)（无填充），设备ID 来自原生 DeviceUtils。
///
/// 缓存与刷新策略：
/// - 应用启动即后台拉取一次；成功则覆盖 SharedPreferences 缓存。
/// - 之后每 1 小时自动刷新一次。
/// - 任何一次拉取失败都保留旧缓存数据（界面继续显示旧列表）。
/// - 启动时若拉取失败，列表先展示上一次缓存的数据。
class RemoteBackgroundService extends ChangeNotifier {
  static const String apiUrl = "http://hellovpn.cn:12345/tvbox/tvbox/wallpaper/all";
  static const String origin = "http://hellovpn.cn:12345";
  static const String targetCategory = "背景色";
  static const String _cacheKey = "remote_bg_items_cache";
  /// 2026-11-13 起缓存全部类别（壁纸「系统自带」图源需要），单存。
  static const String _allCacheKey = "remote_bg_all_cache";
  static const Duration _refreshInterval = Duration(hours: 1);

  final FLauncherChannel _channel;

  bool _loading = false;
  String? _error;
  /// 全部类别 → 图片列表（保持接口返回顺序）。
  Map<String, List<RemoteBackgroundItem>> _categories = const {};
  Timer? _refreshTimer;

  bool get loading => _loading;
  String? get error => _error;
  /// 「背景色」类别（主题页第二页背景用）。
  List<RemoteBackgroundItem> get items => itemsFor(targetCategory);
  /// 接口返回的全部类别名（保持接口顺序）。
  List<String> get categoryNames => _categories.keys.toList(growable: false);
  /// 指定类别的图片列表（无此类别 → 空列表）。
  List<RemoteBackgroundItem> itemsFor(String category) =>
      _categories[category] ?? const [];

  RemoteBackgroundService(this._channel) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await _loadCache();
    // 启动即后台更新；失败也不清缓存。
    await fetch();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) => unawaited(fetch()));
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    // 旧缓存（仅「背景色」）：先兜底显示，等拉取成功后由新缓存覆盖。
    try {
      final raw = prefs.getString(_cacheKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final items =
              decoded.map(RemoteBackgroundItem.fromJson).whereType<RemoteBackgroundItem>().toList();
          if (items.isNotEmpty) {
            _categories = {targetCategory: items};
            notifyListeners();
          }
        }
      }
    } catch (_) {
      // 缓存损坏就忽略，等下一次成功拉取重建。
    }
    // 全部类别缓存（新版）。
    try {
      final raw = prefs.getString(_allCacheKey);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      _categories = _decodeCategories(decoded);
      if (_categories.isNotEmpty) notifyListeners();
    } catch (_) {}
  }

  /// 缓存文件格式解码：List of {"c": 类别名, "i": [RemoteBackgroundItem…]}。
  static Map<String, List<RemoteBackgroundItem>> _decodeCategories(Object? decoded) {
    final result = <String, List<RemoteBackgroundItem>>{};
    if (decoded is! List) return result;
    for (final g in decoded) {
      if (g is! Map) continue;
      final category = g["c"]?.toString() ?? "";
      if (category.isEmpty) continue;
      final rawItems = g["i"];
      if (rawItems is! List) continue;
      final items = <RemoteBackgroundItem>[];
      for (final f in rawItems) {
        final it = RemoteBackgroundItem.fromJson(f);
        if (it == null) continue;
        // thumbnail 可能为相对路径（/tvbox/thumbs/...），补 origin。
        var thumb = it.thumbnailUrl;
        if (thumb.isNotEmpty && !thumb.startsWith("http")) thumb = origin + thumb;
        items.add(RemoteBackgroundItem(thumbnailUrl: thumb, url: it.url, name: it.name));
      }
      if (items.isNotEmpty) result[category] = items;
    }
    return result;
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_allCacheKey, jsonEncode(_categories.entries
          .map((e) => {"c": e.key, "i": e.value.map((i) => i.toJson()).toList()})
          .toList()));
    } catch (_) {}
  }

  static String _idHeader(String deviceId) =>
      base64Url.encode(utf8.encode(deviceId)).replaceAll('=', '');

  Future<void> fetch() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final deviceId = await _channel.getDeviceId() ?? "unknown";
      final client = HttpClient();
      try {
        final request = await client.getUrl(Uri.parse(apiUrl));
        request.headers.set(HttpHeaders.acceptHeader, "application/json");
        request.headers.set("id", _idHeader(deviceId));
        final response = await request.close().timeout(const Duration(seconds: 15));
        if (response.statusCode != 200) {
          // 失败保留旧数据。
          _error = "HTTP ${response.statusCode}";
          debugPrint("RemoteBackgroundService.fetch error: $_error");
          return;
        }
        final body = await utf8.decoder.bind(response).join();
        final decoded = jsonDecode(body);
        // 接口原始报文：[{"category":…, "files":[{"thumbnail","size","name","url"}]}]
        // 注意与缓存格式（{"c","i"} + {"t","u","n"}）不同，这里直接解码，
        // 不要再过 _decodeCategories（它吃的是缓存格式）。
        final categories = <String, List<RemoteBackgroundItem>>{};
        if (decoded is List) {
          for (final group in decoded) {
            if (group is! Map) continue;
            final category = group["category"]?.toString() ?? "";
            final files = group["files"];
            if (category.isEmpty || files is! List) continue;
            final items = <RemoteBackgroundItem>[];
            for (final f in files) {
              if (f is! Map) continue;
              final url = RemoteBackgroundItem.poolUrl(f["url"]?.toString() ?? "");
              if (url.isEmpty) continue;
              final thumbRaw = f["thumbnail"]?.toString() ?? "";
              final thumb = thumbRaw.isEmpty
                  ? url
                  : (thumbRaw.startsWith("http") ? thumbRaw : origin + thumbRaw);
              items.add(RemoteBackgroundItem(thumbnailUrl: thumb, url: url, name: f["name"]?.toString() ?? ""));
            }
            if (items.isNotEmpty) categories[category] = items;
          }
        }
        _categories = categories;
        if (_categories.isEmpty) {
          _error = "bad payload";
          debugPrint("RemoteBackgroundService.fetch error: bad payload, body head=${body.length > 200 ? body.substring(0, 200) : body}");
          return;
        }
        unawaited(_saveCache());
      } finally {
        client.close();
      }
    } catch (e) {
      // 失败保留旧数据。
      _error = e.toString();
      debugPrint("RemoteBackgroundService.fetch error: $_error");
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
