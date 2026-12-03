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

import 'package:flutter/services.dart';

/// shelltv 最低可用 versionCode（对应 2.1）。低于此值按未安装处理，
/// 走下载升级流程（2026-11-23 用户要求降为 20 方便测试，2026-11-24
/// 用户要求改回 21）。
const int kShelltvMinVersionCode = 21;

class FLauncherChannel {
  static const _methodChannel = MethodChannel('me.efesser.flauncher/method');
  static const _appsEventChannel =
      EventChannel('me.efesser.flauncher/event_apps');
  static const _networkEventChannel =
      EventChannel('me.efesser.flauncher/event_network');
  static const _notificationsEventChannel =
      EventChannel('me.efesser.flauncher/event_notifications');
  static const _notifPermEventChannel =
      EventChannel('me.efesser.flauncher/event_notif_perm');
  static const _weatherEventChannel =
      EventChannel('me.efesser.flauncher/event_weather');
  static const _watchNextEventChannel =
      EventChannel('me.efesser.flauncher/event_watch_next');

  Future<List<Map<dynamic, dynamic>>> getApplications() async {
    try {
      List<Map<dynamic, dynamic>>? applications =
          await _methodChannel.invokeListMethod("getApplications");
      return applications ?? const [];
    } catch (_) {
      return const [];
    }
  }

  /// 设备标识（厂商-型号-ANDROID_ID），供网络接口请求头使用。
  Future<String?> getDeviceId() async {
    try {
      return await _methodChannel.invokeMethod("getDeviceId");
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List> getApplicationBanner(String packageName) async {
    try {
      final Uint8List? bytes = await _methodChannel.invokeMethod(
          "getApplicationBanner", packageName);
      return bytes ?? Uint8List(0);
    } catch (_) {
      return Uint8List(0);
    }
  }

  Future<Uint8List> getApplicationIcon(String packageName) async {
    try {
      final Uint8List? bytes =
          await _methodChannel.invokeMethod("getApplicationIcon", packageName);
      return bytes ?? Uint8List(0);
    } catch (_) {
      return Uint8List(0);
    }
  }

  Future<void> launchActivityFromAction(String action) async =>
      await _methodChannel.invokeMethod('launchActivityFromAction', action);

  Future<void> launchApp(String packageName) async =>
      await _methodChannel.invokeMethod('launchApp', packageName);

  Future<bool> openUrl(String url) async {
    try {
      final bool? success = await _methodChannel.invokeMethod("openUrl", url);
      return success ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 用片名+元数据调起 TVBox（先首页初始化再跳快搜，见 MainActivity）。
  /// [year]/[actors]/[directors]/[regions]/[genres] 作为匹配标签透传，
  /// 提高多候选时选中正确影片的概率（shelltv getMostLikelyOne）。
  Future<bool> launchTvBoxSearch(
    String title, {
    String? year,
    String? actors,
    String? directors,
    String? regions,
    String? genres,
  }) async {
    try {
      final bool? success =
          await _methodChannel.invokeMethod("launchTvBoxSearch", {
        "title": title,
        if (year != null) "year": year,
        if (actors != null) "actors": actors,
        if (directors != null) "directors": directors,
        if (regions != null) "regions": regions,
        if (genres != null) "genres": genres,
      });
      return success ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 2026-11-23 当贝 ROM 会把已装应用对 PM 查询隐身（版本检测误报未安装），
  /// 海报点击前先同步直拉快搜探活；true=已拉起，不再弹安装。
  Future<bool> tryLaunchShelltvSearch(
    String title, {
    String? year,
    String? actors,
    String? directors,
    String? regions,
    String? genres,
  }) async {
    try {
      final bool? success =
          await _methodChannel.invokeMethod("tryLaunchShelltvSearch", {
        "title": title,
        if (year != null) "year": year,
        if (actors != null) "actors": actors,
        if (directors != null) "directors": directors,
        if (regions != null) "regions": regions,
        if (genres != null) "genres": genres,
      });
      return success ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> launchTvBoxHistory() async {
    try {
      final bool? success =
          await _methodChannel.invokeMethod("launchTvBoxHistory");
      return success ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 2026-11-24 用户要求：状态栏【直播】入口。
  /// 冷启动先走 shelltv Home 初始化再跳直播页；热启动直接直播页。
  Future<bool> launchTvBoxLive() async {
    try {
      final bool? success =
          await _methodChannel.invokeMethod("launchTvBoxLive");
      return success ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 2026-11-24 当贝 ROM 隐身对策：先同步直拉直播探活。
  Future<bool> tryLaunchShelltvLive() async {
    try {
      final bool? success =
          await _methodChannel.invokeMethod("tryLaunchShelltvLive");
      return success ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openSettings() async =>
      await _methodChannel.invokeMethod('openSettings');

  Future<void> openDevelopmentSettings() async =>
      await _methodChannel.invokeMethod('openDevelopmentSettings');

  // ============ APK 安装器（2026-11-15） ============

  Future<Map<dynamic, dynamic>?> getApkInfo(String path) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
          'getApkInfo', path);

  Future<List<Map<dynamic, dynamic>>> listFiles(String path) async {
    final List<dynamic>? r =
        await _methodChannel.invokeListMethod('listFiles', path);
    return r?.cast<Map<dynamic, dynamic>>() ?? const [];
  }

  Future<int> installApk(String path) async =>
      await _methodChannel.invokeMethod('installApk', path) ?? -1;

  Future<Map<dynamic, dynamic>?> pollInstallResult() async =>
      await _methodChannel
          .invokeMethod<Map<dynamic, dynamic>>('pollInstallResult');

  /// 2026-11-24 系统级安装入口：ApkInstallActivity 收到外部 VIEW apk intent
  /// 后复制到缓存目录，Flutter 启动/回到前台时拉取并弹统一安装卡片。
  /// 返回后原生队列即清空；轮空返回空列表。
  Future<List<String>> consumePendingApkInstall() async {
    final List<dynamic>? r =
        await _methodChannel.invokeListMethod('consumePendingApkInstall');
    return r?.cast<String>() ?? const [];
  }

  /// 安装兜底（2026-11-24 用户要求）：自家 PackageInstaller session
  /// 不可用（创建失败 / 被系统策略 block）时调起系统缺省安装界面，
  /// 原生经 FileProvider 发 content:// 授权。返回 0=已调起。
  Future<int> fallbackSystemInstall(String path) async {
    final r = await _methodChannel
        .invokeMethod('fallbackSystemInstall', {'path': path});
    return (r as num?)?.toInt() ?? -1;
  }

  Future<bool> canInstallPackages() async =>
      await _methodChannel.invokeMethod('canInstallPackages') ?? false;

  // ============ ShellTV 下载安装（2026-11-23） ============

  /// shelltv（cn.hellovpn.tvbox.shell）是否已安装。
  Future<bool> isShelltvInstalled() async =>
      await _methodChannel.invokeMethod('isShelltvInstalled') ?? false;

  /// shelltv 已安装则返回其 versionCode，未安装返回 -1。
  /// 2026-11-23 用户要求：版本低于 [kShelltvMinVersionCode] 的旧版
  /// 播放功能不可用，同样走下载升级流程。
  /// shelltv 版本号；-1 未安装、-2 已停用（2026-11-23 db 盒实证：
  /// 停用被当未安装引导装旧版 → INSTALL_FAILED_VERSION_DOWNGRADE）。
  Future<int> getShelltvVersionCode() async =>
      (await _methodChannel.invokeMethod<int>('getShelltvVersionCode')) ?? -1;

  /// 从 gitee releases（shelltv/ShellTV）取 shelltv 最新版本与 APK 下载
  /// 地址；失败返回 null。返回 Map：versionCode(int)、versionName(String)、
  /// url(String)。
  /// 2026-12-03 用户要求：弃用原 hellovpn changelog 接口
  /// （hellovpn.cn:12345，参照 shelltv HelloInterface.getChangelog 的实现）。
  Future<Map<dynamic, dynamic>?> fetchShelltvLatestRelease() async =>
      await _methodChannel.invokeMethod('fetchShelltvDownloadUrl');

  /// 2026-12-03 用户要求：启动后自检升级——从 gitee releases（shelltv/66TV）
  /// 取本应用最新发行版的版本/概要与 APK 下载地址；失败返回 null。
  /// 返回 Map：versionCode(int，tag 数字段)、versionName(String，发行名)、
  /// tag(String，原始标签，版本比对与展示用)、notes(String，发行概要)、
  /// url(String)。
  Future<Map<dynamic, dynamic>?> fetchOwnLatestRelease() async =>
      await _methodChannel.invokeMethod('fetchOwnLatestRelease');

  // 2026-11-15 本机浏览前置门：targetSdk35 下 FUSE 按存储权限过滤外置卷
  // 文件可见性（没授权时只能看到目录看不到文件，Mbox 实测）。
  Future<bool> canReadExternalStorage() async =>
      await _methodChannel.invokeMethod('canReadExternalStorage') ?? false;

  /// 返回 true = 已即时授权（API 30-32 运行时弹窗且用户允许），调用方应立即刷新。
  Future<bool> grantStorageAccess() async =>
      await _methodChannel.invokeMethod('grantStorageAccess') ?? false;

  Future<bool> openInstallUnknownAppsSettings() async =>
      await _methodChannel.invokeMethod('openInstallUnknownAppsSettings') ??
      false;

  Future<void> openAppInfo(String packageName) async =>
      await _methodChannel.invokeMethod('openAppInfo', packageName);

  Future<void> uninstallApp(String packageName) async =>
      await _methodChannel.invokeMethod('uninstallApp', packageName);

  Future<bool> isDefaultLauncher() async =>
      await _methodChannel.invokeMethod('isDefaultLauncher');

  Future<bool> checkForGetContentAvailability() async =>
      await _methodChannel.invokeMethod("checkForGetContentAvailability");

  Future<Map<String, dynamic>> getActiveNetworkInformation() async {
    Map<dynamic, dynamic> map =
        await _methodChannel.invokeMethod("getActiveNetworkInformation");
    return map.cast<String, dynamic>();
  }

  Future<int> getDailyDataUsage() async {
    try {
      final int usage = await _methodChannel.invokeMethod("getDailyDataUsage");
      return usage;
    } on PlatformException catch (_) {
      return -1;
    }
  }

  Future<int> getWeeklyDataUsage() async {
    try {
      final int usage = await _methodChannel.invokeMethod("getWeeklyDataUsage");
      return usage;
    } on PlatformException catch (_) {
      return -1;
    }
  }

  Future<int> getMonthlyDataUsage() async {
    try {
      final int usage =
          await _methodChannel.invokeMethod("getMonthlyDataUsage");
      return usage;
    } on PlatformException catch (_) {
      return -1;
    }
  }

  Future<bool> checkUsageStatsPermission() async =>
      await _methodChannel.invokeMethod("checkUsageStatsPermission");

  Future<void> requestUsageStatsPermission() async =>
      await _methodChannel.invokeMethod("requestUsageStatsPermission");

  Future<void> openWifiSettings() async =>
      await _methodChannel.invokeMethod("openWifiSettings");

  Future<void> openVpnSettings() async {
    try {
      await _methodChannel.invokeMethod("openVpnSettings");
    } catch (_) {
      // Ignore error in non-Android or test environments
    }
  }

  Future<void> openDefaultLauncherSettings() async =>
      await _methodChannel.invokeMethod("openDefaultLauncherSettings");

  Future<void> playClickSound() async {
    try {
      await _methodChannel.invokeMethod("playClickSound");
    } catch (_) {
      // Ignore error in non-Android or test environments
    }
  }

  Future<void> startAmbientMode() async =>
      await _methodChannel.invokeMethod("startAmbientMode");

  void addAppsChangedListener(void Function(Map<String, dynamic>) listener) =>
      _appsEventChannel.receiveBroadcastStream().listen((event) {
        Map<dynamic, dynamic> eventMap = event;
        listener(eventMap.cast<String, dynamic>());
      });

  void addNetworkChangedListener(
          void Function(Map<String, dynamic>) listener) =>
      _networkEventChannel.receiveBroadcastStream().listen((event) {
        Map<dynamic, dynamic> eventMap = event;
        listener(eventMap.cast<String, dynamic>());
      });

  Future<List<Map<dynamic, dynamic>>> getTvInputs() async {
    try {
      final List<dynamic> inputs =
          await _methodChannel.invokeMethod("getTvInputs");
      return inputs.cast<Map<dynamic, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<bool> launchTvInput(String inputId) async {
    try {
      final bool success =
          await _methodChannel.invokeMethod("launchTvInput", inputId);
      return success;
    } catch (_) {
      return false;
    }
  }

  Future<bool> checkNotificationListenerPermission() async =>
      await _methodChannel.invokeMethod("checkNotificationListenerPermission");

  Future<bool> requestNotificationListenerPermission() async {
    final bool? success = await _methodChannel
        .invokeMethod<bool>("requestNotificationListenerPermission");
    return success ?? false;
  }

  Future<bool> openAppNotificationSettings() async {
    final bool? success =
        await _methodChannel.invokeMethod<bool>("openAppNotificationSettings");
    return success ?? false;
  }

  Future<bool> checkOverlayPermission() async =>
      await _methodChannel.invokeMethod("checkOverlayPermission");

  Future<bool> requestOverlayPermission() async {
    final bool? success =
        await _methodChannel.invokeMethod<bool>("requestOverlayPermission");
    return success ?? false;
  }

  Future<bool> checkAccessibilityPermission() async =>
      await _methodChannel.invokeMethod("checkAccessibilityPermission");

  Future<bool> requestAccessibilityPermission() async {
    final bool? success = await _methodChannel
        .invokeMethod<bool>("requestAccessibilityPermission");
    return success ?? false;
  }

  Future<List<Map<dynamic, dynamic>>> getActiveNotifications() async {
    try {
      final List<dynamic> list =
          await _methodChannel.invokeMethod("getActiveNotifications");
      return list.cast<Map<dynamic, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  StreamSubscription addNotificationsChangedListener(
          void Function(List<Map<dynamic, dynamic>>) listener) =>
      _notificationsEventChannel.receiveBroadcastStream().listen((event) {
        final List<dynamic> eventList = event;
        listener(eventList.cast<Map<dynamic, dynamic>>());
      });

  /// 通知使用权设置项（enabled_notification_listeners）变化事件，ROM 无关。
  StreamSubscription<dynamic> addNotifPermChangedListener(
          void Function(dynamic) onEvent) =>
      _notifPermEventChannel.receiveBroadcastStream().listen(onEvent);

  Future<bool> dismissNotification(String key) async {
    try {
      final bool success = await _methodChannel
          .invokeMethod("dismissNotification", {"key": key});
      return success;
    } catch (_) {
      return false;
    }
  }

  Future<bool> dismissAllNotifications() async {
    try {
      final bool success =
          await _methodChannel.invokeMethod("dismissAllNotifications");
      return success;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<dynamic, dynamic>>> getWatchNextPrograms() async {
    try {
      final List<dynamic>? list =
          await _methodChannel.invokeMethod("getWatchNextPrograms");
      return list?.cast<Map<dynamic, dynamic>>() ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> launchWatchNextProgram(String intentUri) async {
    try {
      final bool success = await _methodChannel
          .invokeMethod("launchWatchNextProgram", {"intentUri": intentUri});
      return success;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteWatchNextProgram(int id) async {
    try {
      final bool? success = await _methodChannel
          .invokeMethod<bool>("deleteWatchNextProgram", {"id": id});
      return success ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 存储权限（本地文件夹图源）。manifest 声明但从未运行时申请时，
  /// 读取共享存储文件夹会抛 FileSystemException → 计数 0 → 误报。
  Future<bool> checkStoragePermission() async {
    try {
      final bool? allowed =
          await _methodChannel.invokeMethod<bool>("checkStoragePermission");
      return allowed ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestStoragePermission() async {
    try {
      final bool? allowed =
          await _methodChannel.invokeMethod<bool>("requestStoragePermission");
      return allowed ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> checkWatchNextPermission() async {
    try {
      final bool? allowed =
          await _methodChannel.invokeMethod<bool>("checkWatchNextPermission");
      return allowed ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestWatchNextPermission() async {
    try {
      final bool? allowed =
          await _methodChannel.invokeMethod<bool>("requestWatchNextPermission");
      return allowed ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<String?> getLatestWeatherData() async {
    try {
      final String? json =
          await _methodChannel.invokeMethod("getLatestWeatherData");
      return json;
    } catch (_) {
      return null;
    }
  }

  Future<bool> isBreezyWeatherInstalled() async {
    try {
      final bool? installed =
          await _methodChannel.invokeMethod<bool>("isBreezyWeatherInstalled");
      return installed ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openBreezyWeather() async {
    try {
      final bool? opened =
          await _methodChannel.invokeMethod<bool>("openBreezyWeather");
      return opened ?? false;
    } catch (_) {
      return false;
    }
  }

  StreamSubscription<dynamic> addWeatherChangedListener(
          void Function(dynamic) onEvent) =>
      _weatherEventChannel.receiveBroadcastStream().listen(onEvent);

  StreamSubscription<dynamic> addWatchNextChangedListener(
          void Function(dynamic) onEvent) =>
      _watchNextEventChannel.receiveBroadcastStream().listen(onEvent);
}
