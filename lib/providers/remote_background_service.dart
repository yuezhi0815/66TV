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

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/providers/builtin_pools_service.dart';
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
    final url = o["u"]?.toString() ?? "";
    if (url.isEmpty) return null;
    return RemoteBackgroundItem(
      thumbnailUrl: o["t"]?.toString() ?? url,
      url: url,
      name: o["n"]?.toString() ?? "",
    );
  }
}

/// 主题页「背景色」数据源：2026-12-03 起壁纸池/应用池下沉到 APK 内，
/// 本类变成 [BuiltinPoolsService] 的适配层——保留既有字段与方法签名
/// （thumbnailUrl 回退为全图 url，调用方零改动），内部数据全部来自
/// BuiltinPoolsService（壁纸类别 = 66TV 仓 wallpaper/ 子目录；
/// 应用池 = shelltv/apks release tag=all 附件）。
///
/// 同步策略（BuiltinPoolsService 内实现）：启动即后台同步一次，
/// 之后每 1 小时刷新一次；失败保留旧缓存数据。
class RemoteBackgroundService extends ChangeNotifier {
  static const String targetCategory = "背景色";

  final BuiltinPoolsService _pools;

  bool get loading => _pools.loading;
  String? get error => _pools.error;
  /// 「背景色」类别（主题页第二页背景用）。
  List<RemoteBackgroundItem> get items => itemsFor(targetCategory);
  /// 全部类别名（保持同步顺序）。
  List<String> get categoryNames => _pools.categoryNames;
  /// 指定类别的图片列表（无此类别 → 空列表）。
  List<RemoteBackgroundItem> itemsFor(String category) => _pools
      .itemsFor(category)
      .map((u) => RemoteBackgroundItem(thumbnailUrl: u, url: u, name: ""))
      .toList(growable: false);

  RemoteBackgroundService(FLauncherChannel channel, BuiltinPoolsService pools)
      : _pools = pools {
    _pools.addListener(notifyListeners);
    // 一次性清理 2026-12-03 之前的前端服务器缓存键（保留旧数据无意义，
    // 数据源已换，旧缓存里全是服务器清单）。
    unawaited(cleanLegacyCache());
  }

  @override
  void dispose() {
    _pools.removeListener(notifyListeners);
    super.dispose();
  }

  /// 清理 SharedPreferences 里 2026-12-03 之前的前端服务器缓存键。
  static Future<void> cleanLegacyCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("remote_bg_items_cache");
      await prefs.remove("remote_bg_all_cache");
    } catch (_) {}
  }
}
