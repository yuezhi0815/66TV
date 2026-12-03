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
import 'dart:ui';

import 'package:flauncher/database.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/launcher_state.dart';
import 'package:flauncher/providers/network_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/brightness_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/providers/tv_inputs_service.dart';
import 'package:flauncher/providers/notifications_service.dart';
import 'package:flauncher/providers/watch_next_service.dart';
import 'package:flauncher/providers/weather_api_service.dart';
import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/providers/backup_service.dart';
import 'package:flauncher/providers/douban_service.dart';
import 'package:flauncher/providers/install_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flauncher/providers/builtin_pools_service.dart';
import 'package:flauncher/providers/remote_background_service.dart';

import 'flauncher_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting();

  // 沉浸式全屏 + 系统栏透明：避免 ROM 状态栏黑条压在 Flutter 顶栏上，
  // 壁纸直接透到屏幕顶边。
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // LRU Image Cache bounds. Full-screen wallpapers decode to 8–33MB each
  // (1080p–4K RGBA); a 35MB cap caused constant evict/re-decode on every
  // home⇄apps page switch ("背景色切换滞后"). 128MB comfortably holds the
  // two page backgrounds plus decoded app icons.
  // 2026-11-17：切页图标重载治理——banner 经 ResizeImage 限宽 960px 后单张
  // ~2MB、icon 256px ~0.25MB，几十个应用 + 两张壁纸约 120MB；上限翻一倍给
  // 足余量，避免 decoded 图被逐出后每次切页整页重解码。
  PaintingBinding.instance.imageCache.maximumSizeBytes = 256 * 1024 * 1024; // 256MB max RAM
  PaintingBinding.instance.imageCache.maximumSize = 300; // max 300 images

  // Release decoded GPU textures when an app takes foreground
  AppLifecycleListener(
    onStateChange: (state) {
      if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
      }
    },
  );

  // Global Error Boundary & Crash Protection
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('FLauncher Error Boundary: ${details.exception}');
    debugPrint('FLauncher Error Stack: ${details.stack}');
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('FLauncher Platform Error Boundary: $error');
    return true; // handled, don't crash process
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFF0F0F0F),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 48),
              const SizedBox(height: 12),
              const Text(
                'Something went wrong',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                details.exceptionAsString(),
                style: const TextStyle(color: Colors.white70, fontSize: 11),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  };

  final sharedPreferences = await SharedPreferences.getInstance();
  final fLauncherChannel = FLauncherChannel();
  final fLauncherDatabase = FLauncherDatabase(connect());

  runApp(MultiProvider(
      providers: [
        Provider<BackupService>(
          create: (_) => BackupService(fLauncherDatabase, sharedPreferences),
        ),
        // 2026-11-18 提升为全局 Provider：安装推送页与备份管理页共用同一台
        // 局域网 HTTP 服务器（8686）。backupFilesProvider 供 /backups 下载路由
        // 枚举可下载的备份文件（白名单，防路径穿越）。
        ChangeNotifierProvider(
          create: (context) {
            final service = InstallService(fLauncherChannel);
            service.backupFilesProvider = () async {
              final entries = await Provider.of<BackupService>(context, listen: false)
                  .getBackupFiles();
              return entries.map((e) => e.file).toList();
            };
            return service;
          },
        ),
        ChangeNotifierProvider(
            create: (_) => SettingsService(sharedPreferences),
            lazy: false),
        ChangeNotifierProvider(
            create: (context) {
              SettingsService settingsService = Provider.of(context, listen: false);
              return AppsService(fLauncherChannel, fLauncherDatabase, settingsService);
            }),
        ChangeNotifierProvider(create: (_) => LauncherState()),
        ChangeNotifierProvider(create: (_) => NetworkService(fLauncherChannel)),
        // 2026-12-03 壁纸池/应用池下沉到 APK 内置源：BuiltinPoolsService
        // 启动即后台同步一次、之后每小时一次（gitee 直取，不经前端
        // 服务器）。RemoteBackgroundService 变成它的适配层（保留旧 API
        // 签名，调用方零改动）。必须 lazy:false 且先于 WallpaperService。
        ChangeNotifierProvider(lazy: false, create: (_) => BuiltinPoolsService()),
        ChangeNotifierProvider(lazy: false, create: (context) => RemoteBackgroundService(
            fLauncherChannel, Provider.of<BuiltinPoolsService>(context, listen: false))),
        ChangeNotifierProvider(
            create: (context) {
              SettingsService settingsService = Provider.of(context, listen: false);
              RemoteBackgroundService remoteBackground = Provider.of(context, listen: false);
              return WallpaperService(fLauncherChannel, settingsService, remoteBackground);
            }
        ),
        ChangeNotifierProvider(
            create: (_) => BrightnessService(sharedPreferences),
            lazy: false),
        ChangeNotifierProvider(create: (_) => TvInputsService(fLauncherChannel)),
        ChangeNotifierProvider(create: (_) => NotificationsService(fLauncherChannel)),
        ChangeNotifierProvider(create: (_) => WatchNextService(fLauncherChannel)),
        ChangeNotifierProvider(create: (_) => WeatherService(fLauncherChannel)),
        ChangeNotifierProvider(
            create: (context) {
              final service = DoubanService(sharedPreferences);
              // 2026-11-24 用户要求：设置里关闭【热播推荐】显示时，不启动数据更新。
              service.setEnabled(Provider.of<SettingsService>(context, listen: false).showHotRecommendations);
              return service;
            },
            lazy: false),
        ChangeNotifierProvider(
            create: (context) => WeatherApiService(
                Provider.of<SettingsService>(context, listen: false),
                sharedPreferences),
            lazy: false),
      ],
      child: FLauncherApp()
    )
  );
}