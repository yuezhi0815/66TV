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
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/providers/builtin_pools_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 「背景色」远程壁纸列表中的一项。
class RemoteBackgroundItem {
  final String thumbnailUrl;
  final String url;
  final String name;

  /// 本地缩略图文件路径（APK 端为「背景色」类别生成的小图缓存；
  /// 为 null 时网格直接走 [thumbnailUrl] 网络加载）。
  final String? thumbnailFile;

  const RemoteBackgroundItem({
    required this.thumbnailUrl,
    required this.url,
    required this.name,
    this.thumbnailFile,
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

  /// 本地缩略图缓存：url → 磁盘小图路径。仅对「背景色」类别生成（
  /// 2026-12-03 用户要求：只给应用页背景色网格做缩略图，其他类别
  /// 网格不常用，直接加载全图）。
  final Map<String, String> _thumbnailPaths = {};

  bool get loading => _pools.loading;
  String? get error => _pools.error;
  /// 「背景色」类别（主题页第二页背景用）。
  List<RemoteBackgroundItem> get items => itemsFor(targetCategory);
  /// 全部类别名（保持同步顺序）。
  List<String> get categoryNames => _pools.categoryNames;
  /// 指定类别的图片列表（无此类别 → 空列表）。
  List<RemoteBackgroundItem> itemsFor(String category) => _pools
      .itemsFor(category)
      .map((u) => RemoteBackgroundItem(
            thumbnailUrl: _thumbnailPaths[u] ?? u,
            url: u,
            name: "",
            thumbnailFile: _thumbnailPaths[u],
          ))
      .toList(growable: false);

  RemoteBackgroundService(FLauncherChannel channel, BuiltinPoolsService pools)
      : _pools = pools {
    _pools.addListener(_onPoolsChanged);
    // 一次性清理 2026-12-03 之前的前端服务器缓存键（保留旧数据无意义，
    // 数据源已换，旧缓存里全是服务器清单）。
    unawaited(cleanLegacyCache());
  }

  @override
  void dispose() {
    _pools.removeListener(_onPoolsChanged);
    super.dispose();
  }

  void _onPoolsChanged() {
    notifyListeners();
    // 池数据变了（首次同步成功 / 每小时刷新）→ 后台补齐「背景色」缩略图。
    if (_pools.categoryNames.isNotEmpty && !_thumbsLoading) {
      unawaited(_ensureThumbnails());
    }
  }

  // ==================== 「背景色」本地缩略图 ====================

  bool _thumbsLoading = false;

  /// 缓存目录：supportDir/thumbs_bg。
  static Future<Directory> _thumbsDir() async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory("${support.path}/thumbs_bg");
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static String _thumbFileName(String url) {
    // 用 URL 的 hash 做文件名（确定性），保留扩展名。
    final ext = url.contains(".")
        ? url.substring(url.lastIndexOf(".")).split("?").first
        : ".jpg";
    return "${url.hashCode}$ext";
  }

  Future<void> _ensureThumbnails() async {
    if (_thumbsLoading) return;
    _thumbsLoading = true;
    try {
      final urls = _pools.itemsFor(targetCategory);
      if (urls.isEmpty) return;
      final dir = await _thumbsDir();
      for (final url in urls) {
        if (_thumbnailPaths.containsKey(url)) continue;
        final file = File("${dir.path}/${_thumbFileName(url)}");
        if (await file.exists()) {
          _thumbnailPaths[url] = file.path;
          continue;
        }
        // 下载全图 → 解码 → 等比缩到宽 480 → JPEG 编码落盘。
        try {
          final bytes = await _downloadBytes(url);
          if (bytes == null) continue;
          final thumb = await _resizeToWidth(bytes, 480);
          await file.writeAsBytes(thumb, flush: true);
          _thumbnailPaths[url] = file.path;
        } catch (_) {
          // 单张失败跳过（网格会回退全图）。
        }
      }
      notifyListeners();
      debugPrint("RemoteBackgroundService.thumbs ready: "
          "${_thumbnailPaths.length}/${urls.length}");
    } catch (_) {
      // 缩略图整体失败不影响功能（回退全图）。
    } finally {
      _thumbsLoading = false;
    }
  }

  Future<Uint8List?> _downloadBytes(String url) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response =
          await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;
      final chunks = await response.toList();
      final total = chunks.fold<int>(0, (sum, c) => sum + c.length);
      final result = Uint8List(total);
      var offset = 0;
      for (final c in chunks) {
        result.setRange(offset, offset + c.length, c);
        offset += c.length;
      }
      return result;
    } finally {
      client.close();
    }
  }

  static Future<Uint8List> _resizeToWidth(Uint8List bytes, int targetWidth) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    try {
      final srcW = image.width;
      final srcH = image.height;
      if (srcW <= targetWidth) {
        // 原图已够小，直接转 JPEG 落盘（仍省解码内存）。
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        return byteData!.buffer.asUint8List();
      }
      final dstH = (srcH * targetWidth / srcW).round();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, srcW.toDouble(), srcH.toDouble()),
        Rect.fromLTWH(0, 0, targetWidth.toDouble(), dstH.toDouble()),
        Paint()..filterQuality = FilterQuality.medium,
      );
      final picture = recorder.endRecording();
      final resized = await picture.toImage(targetWidth, dstH);
      try {
        final byteData =
            await resized.toByteData(format: ui.ImageByteFormat.png);
        return byteData!.buffer.asUint8List();
      } finally {
        resized.dispose();
      }
    } finally {
      image.dispose();
    }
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
