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

import 'dart:io';
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/gradients.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/remote_background_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Image channels managed by [WallpaperService]:
///  - [channelHome]: the home page wallpaper (首页壁纸).
///  - [channelApps]: the apps page background (第二页背景).
///  - [channelScreensaver]: the screensaver image (屏保), consumed by the
///    native ClockScreensaverService which reads the channel file from the
///    app documents directory.
class WallpaperService extends ChangeNotifier with WidgetsBindingObserver {
  /// Value of the required `id` request header, Base64-encoded before sending.
  static const String remoteWallpaperId = "LtvLauncher";

  static const String channelHome = "home";
  static const String channelApps = "apps";
  static const String channelScreensaver = "screensaver";

  /// Bundled ("系统自带") images per channel, cycled when the channel source
  /// is [WALLPAPER_SOURCE_BUILTIN] or on a manual "next image" request.
  /// 未选任何壁纸时的缺省图（首页壁纸与应用页背景色共用）。
  static const String defaultWallpaperAsset =
      "assets/builtin/default_wallpaper.jpg";

  static const Map<String, List<String>> builtinAssets = {
    channelHome: [
      "assets/builtin/home/home_1.jpg",
      "assets/builtin/home/home_2.jpg",
      "assets/builtin/home/home_3.jpg",
    ],
    channelApps: [
      "assets/builtin/apps/apps_1.jpg",
      "assets/builtin/apps/apps_2.jpg",
    ],
    channelScreensaver: [
      "assets/builtin/screensaver/ss_1.jpg",
      "assets/builtin/screensaver/ss_2.jpg",
    ],
  };

  final FLauncherChannel _fLauncherChannel;
  final SettingsService _settingsService;
  final RemoteBackgroundService _remoteBackground;

  late File _wallpaperFile;
  late File _wallpaperDayFile;
  late File _wallpaperNightFile;
  late File _appsFile;
  late File _screensaverFile;
  late File _remoteAppsBackgroundFile;
  Timer? _timer;
  Timer? _autoUpdateTimer;
  Timer? _backgroundAutoUpdateTimer;

  /// 2026-11-26 db 盒实证：睡屏后 Flutter 不渲染，壁纸/背景自动更新若继续
  /// 每分钟解码新图，被 evict 的图片 GPU 纹理无法释放（GL mtrack 以
  /// ~12MB/分钟线性堆积，3 小时挤爆 4GB；白天亮屏渲染正常则完全不漏，
  /// 见 monitor/db-mem-2026-11-26.csv）。App 不可见时暂停全部更新定时器。
  bool _updateTimersSuspended = false;

  bool _initialized = false;

  SharedPreferences? _prefs;
  Future<SharedPreferences> get _prefsAsync async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  ImageProvider? _wallpaper;
  ImageProvider? _background;

  /// 主题页「背景色」选中的远程图片；非空时优先作为第二页（应用页）背景。
  ImageProvider? _remoteAppsBackground;
  String? _remoteAppsBackgroundUrl;
  int _version = 0;
  int _backgroundVersion = 0;
  int _updateWallpaperCallCount = 0;

  static const String _prefKeyRemoteAppsBg = "apps_bg_remote_url";

  ImageProvider? get wallpaper => _wallpaper;
  ImageProvider? get background => _background;

  /// 应用页实际背景：远程「背景色」优先，其次应用频道本地图。
  ImageProvider? get appsBackground =>
      _remoteAppsBackground ??
      _background ??
      const AssetImage(defaultWallpaperAsset);

  /// DEBUG（2026-12-02 排查应用页换图不生效）：当前背景来源标识。
  String get appsBackgroundSource =>
      _remoteAppsBackground != null
          ? "legacy_remote(${_remoteAppsBackgroundUrl ?? "?"})"
          : _background != null
              ? "apps_channel"
              : "default_asset";
  String? get remoteAppsBackgroundUrl => _remoteAppsBackgroundUrl;
  int get version => _version;
  int get backgroundVersion => _backgroundVersion;

  /// File the native screensaver reads; exposed so settings UI can hint.
  File get screensaverFile => _screensaverFile;

  @visibleForTesting
  bool get isInitialized => _initialized;

  FLauncherGradient get gradient => FLauncherGradients.all.firstWhere(
        (gradient) => gradient.uuid == _settingsService.gradientUuid,
        orElse: () => FLauncherGradients.pitchBlack,
      );

  WallpaperService(
      this._fLauncherChannel, this._settingsService, this._remoteBackground)
      : _wallpaper = null,
        _background = null {
    WidgetsBinding.instance.addObserver(this);
    _settingsService.addListener(_onSettingsChanged);
    _init();
  }

  bool _lastTimeBasedEnabled = false;
  bool _lastAutoUpdateEnabled = false;
  int _lastAutoUpdateIntervalMinutes = 5;
  bool _lastBgAutoUpdateEnabled = false;
  int _lastBgAutoUpdateIntervalMinutes = 30;
  String _lastBackgroundSourceType = WALLPAPER_SOURCE_NONE;
  /// 2026-12-04：主页壁纸配置签名（图源/URL/文件夹/类别/模糊/频率/开关），
  /// 任一变化且处于自动更新模式时立即取一张，不等下一轮 timer。
  String _lastHomeWallpaperConfig = "";

  /// 主页壁纸相关设置的当前值拼串，用于检测「配置被调整」。
  String _homeWallpaperConfig() {
    final s = _settingsService;
    return "${s.wallpaperSourceType}|${s.wallpaperUrl}|${s.wallpaperFolderPath}|"
        "${s.wallpaperCategories.join(',')}|${s.wallpaperBlurLevel}|"
        "${s.autoUpdateWallpaper}|${s.wallpaperUpdateIntervalMinutes}";
  }

  void _onSettingsChanged() {
    final enabled = _settingsService.timeBasedWallpaperEnabled;
    if (enabled != _lastTimeBasedEnabled) {
      _lastTimeBasedEnabled = enabled;
      _updateTimerState();
      _updateWallpaper();
    }

    final autoUpdate = _settingsService.autoUpdateWallpaper;
    final interval = _settingsService.wallpaperUpdateIntervalMinutes;
    if (autoUpdate != _lastAutoUpdateEnabled ||
        interval != _lastAutoUpdateIntervalMinutes) {
      _lastAutoUpdateEnabled = autoUpdate;
      _lastAutoUpdateIntervalMinutes = interval;
      debugPrint(
          "LTV-WP settings changed: autoUpdate=$autoUpdate interval=$interval");
      _rescheduleAutoUpdateTimer();
    }

    // 2026-12-04 用户要求：每次调整主页壁纸（图源/URL/文件夹/类别/模糊/
    // 频率/自动开关），只要处于自动更新模式就立即取一张，不必等下一轮
    // 定时器，否则看不出设置是否生效。用 _initialized 门控避开启动期，
    // 与上面 becameEnabled 的立即取图合并到此，避免重复取两张。
    final homeConfig = _homeWallpaperConfig();
    if (_initialized &&
        homeConfig != _lastHomeWallpaperConfig &&
        _settingsService.autoUpdateWallpaper) {
      debugPrint("LTV-WP home config changed: immediate fetch");
      unawaited(fetchChannel(channelHome));
    }
    _lastHomeWallpaperConfig = homeConfig;

    final bgAutoUpdate = _settingsService.backgroundAutoUpdate;
    final bgInterval = _settingsService.backgroundUpdateIntervalMinutes;
    if (bgAutoUpdate != _lastBgAutoUpdateEnabled ||
        bgInterval != _lastBgAutoUpdateIntervalMinutes) {
      final becameEnabled = bgAutoUpdate && !_lastBgAutoUpdateEnabled;
      _lastBgAutoUpdateEnabled = bgAutoUpdate;
      _lastBgAutoUpdateIntervalMinutes = bgInterval;
      _rescheduleBackgroundTimer();
      if (becameEnabled) {
        unawaited(fetchChannel(channelApps));
      }
    }

    // 2026-11-21：背景色图源切到具体来源（非 none）→ 清掉旧式远程背景，
    // 让 apps 通道文件生效；首次选定来源时立即取一张图。
    final bgSource = _settingsService.backgroundSourceType;
    if (bgSource != _lastBackgroundSourceType) {
      final becameSet = bgSource != WALLPAPER_SOURCE_NONE &&
          _lastBackgroundSourceType == WALLPAPER_SOURCE_NONE;
      _lastBackgroundSourceType = bgSource;
      if (bgSource != WALLPAPER_SOURCE_NONE) {
        unawaited(_clearLegacyRemoteAppsBackground());
      }
      if (becameSet) {
        unawaited(fetchChannel(channelApps));
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        if (!_updateTimersSuspended) {
          _updateTimersSuspended = true;
          _timer?.cancel();
          _timer = null;
          // 2026-12-02：保留首页壁纸轮转定时器。屏保图是首页壁纸的副本，
          // 若连它一起 cancel，进入系统屏保（66TV DreamService）后就没有
          // 任何东西更新 channel_screensaver，图片会永远卡在进屏保那一刻。
          // 后台期间 _applyChannelBytes 只写文件、不做 evict/warm（GPU 纹理
          // 操作），因此不会复现 2026-11-26 睡屏时的内存泄漏。
          // _autoUpdateTimer?.cancel();  ← 故意不取消
          // _autoUpdateTimer = null;
          _backgroundAutoUpdateTimer?.cancel();
          _backgroundAutoUpdateTimer = null;
          debugPrint("LTV-WP lifecycle $state: update timers suspended (home retained)");
        }
        break;
      case AppLifecycleState.resumed:
        if (_updateTimersSuspended) {
          _updateTimersSuspended = false;
          _updateTimerState();
          _rescheduleAutoUpdateTimer();
          _rescheduleBackgroundTimer();
          debugPrint("LTV-WP lifecycle resumed: update timers restored");
        }
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break; // 瞬时状态（权限框/弹窗），不动定时器。
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settingsService.removeListener(_onSettingsChanged);
    _timer?.cancel();
    _autoUpdateTimer?.cancel();
    _backgroundAutoUpdateTimer?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    final directory = await getApplicationDocumentsDirectory();
    _wallpaperFile = File("${directory.path}/wallpaper");
    _wallpaperDayFile = File("${directory.path}/wallpaper_day");
    _wallpaperNightFile = File("${directory.path}/wallpaper_night");
    _appsFile = File("${directory.path}/channel_apps");
    _screensaverFile = File("${directory.path}/channel_screensaver");
    _remoteAppsBackgroundFile = File("${directory.path}/remote_apps_bg");

    _lastTimeBasedEnabled = _settingsService.timeBasedWallpaperEnabled;
    await _updateWallpaper();
    _updateTimerState();
    await _loadRemoteAppsBackground();

    // 2026-12-02 修复①（应用页重启后背景变缺省图，用户 12-02 反馈）：
    // 应用页渲染 appsBackground = legacy ?? _background ?? 缺省图，而
    // `_background` 自 2026-11-12(1eb9b1ef) 通道机制诞生起就只在同会话
    // 点选时被赋值——reloadBackground() 仅旧相册选取路径调用，冷启动
    // 从不恢复 → 每次重启应用页都落到内置缺省图。启动即按文件恢复。
    if (await _appsFile.exists()) {
      _background = FileImage(_appsFile);
    }
    // 2026-12-02 修复③（「当前使用」角标与实际图历史分叉）：角标读 sp 的
    // channel_applied_ref_apps（仅点选写），而通道文件曾被旧版 init 填充、
    // 切源自动取图（修复②已去掉）覆盖且不同步角标。启动按持久化点选记录
    // 自愈：本地夹图直接重放（幂等本地 IO），源文件已删则清角标；
    // URL 记录不重复下载（避免每次冷启动联网），仅文件丢失时清角标。
    await _healAppsAppliedRef();

    _lastAutoUpdateEnabled = _settingsService.autoUpdateWallpaper;
    _lastAutoUpdateIntervalMinutes =
        _settingsService.wallpaperUpdateIntervalMinutes;
    _lastBgAutoUpdateEnabled = _settingsService.backgroundAutoUpdate;
    _lastBgAutoUpdateIntervalMinutes =
        _settingsService.backgroundUpdateIntervalMinutes;
    _lastBackgroundSourceType = _settingsService.backgroundSourceType;
    _lastHomeWallpaperConfig = _homeWallpaperConfig();
    _initialized = true;
    debugPrint("LTV-WP init: bgSource=${_settingsService.backgroundSourceType} "
        "appsBg=${_remoteAppsBackground != null ? "LEGACY_REMOTE(${_remoteAppsBackgroundUrl})" : "none"}");
    _rescheduleAutoUpdateTimer();
    _rescheduleBackgroundTimer();
    // Initial fill: whenever a channel has a real source, make sure an image
    // is on disk (and on screen) right away. The autoUpdate flags only gate
    // the rotation timers, not this first load.
    if (_settingsService.wallpaperSourceType != WALLPAPER_SOURCE_NONE) {
      unawaited(fetchChannel(channelHome));
    }
    // 2026-12-02 用户反馈「应用页设置与实际不符」根因：init 无条件轮转取新图
    // 覆盖用户点选生效的图。改为仅在通道文件缺失时做初始填充；已有图
    // （含用户点选）保持不动，applied_ref 与实际文件一致。
    if (_settingsService.backgroundSourceType != WALLPAPER_SOURCE_NONE &&
        !_appsFile.existsSync()) {
      unawaited(fetchChannel(channelApps));
    }
  }

  /// 启动自愈：applied_ref（用户点选记录）与 channel_apps 文件历史分叉时
  /// 按记录重放，详见 _init 修复③注释。只处理 apps 通道（角标所在）。
  Future<void> _healAppsAppliedRef() async {
    try {
      final prefs = await _prefsAsync;
      final key = _kAppliedRefPrefix + channelApps;
      final ref = prefs.getString(key);
      if (ref == null || ref.isEmpty) return;
      if (ref.startsWith('/')) {
        // 本地文件夹点选记录：源文件还在 → 重放回通道（幂等）；
        // 源文件已删 → 清角标，通道现有图保留显示。
        final f = File(ref);
        if (await f.exists()) {
          final bytes = await f.readAsBytes();
          if (bytes.isNotEmpty) {
            await _applyChannelBytes(channelApps, bytes);
            if (_remoteAppsBackground != null) {
              await clearLegacyAppsBackgroundIfNeeded();
            }
          }
        } else {
          await prefs.remove(key);
          _appliedRefs.remove(channelApps);
        }
      } else if (!_appsFile.existsSync()) {
        // 远程 URL 点选记录：通道文件已不在（被清/丢），离线无法恢复，
        // 清角标避免「✅ 指着的图根本不存在」。
        await prefs.remove(key);
        _appliedRefs.remove(channelApps);
      }
    } catch (_) {}
  }

  /// File backing [channel].
  File _channelFile(String channel) {
    switch (channel) {
      case channelHome:
        return _wallpaperFile;
      case channelApps:
        return _appsFile;
      case channelScreensaver:
        return _screensaverFile;
      default:
        return _wallpaperFile;
    }
  }

  String _channelSourceType(String channel) {
    switch (channel) {
      case channelHome:
        return _settingsService.wallpaperSourceType;
      case channelApps:
        return _settingsService.backgroundSourceType;
      case channelScreensaver:
        return _settingsService.screensaverImageSourceType;
      default:
        return WALLPAPER_SOURCE_NONE;
    }
  }

  String _channelUrl(String channel) {
    switch (channel) {
      case channelHome:
        return _settingsService.wallpaperUrl;
      case channelApps:
        return _settingsService.backgroundUrl;
      case channelScreensaver:
        return _settingsService.screensaverImageUrl;
      default:
        return "";
    }
  }

  String _channelFolderPath(String channel) {
    switch (channel) {
      case channelHome:
        return _settingsService.wallpaperFolderPath;
      case channelApps:
        return _settingsService.backgroundFolderPath;
      case channelScreensaver:
        return _settingsService.screensaverImageFolderPath;
      default:
        return "";
    }
  }

  /// Starts (or stops) the periodic home wallpaper fetch based on settings.
  /// 2026-11-21：0=不更新（频率下拉第一项），不排定时器。
  void _rescheduleAutoUpdateTimer() {
    _autoUpdateTimer?.cancel();
    _autoUpdateTimer = null;
    if (_updateTimersSuspended) return;
    final minutes = _settingsService.wallpaperUpdateIntervalMinutes;
    if (_settingsService.autoUpdateWallpaper && minutes > 0) {
      debugPrint("LTV-WP auto timer scheduled: every ${minutes}min");
      _autoUpdateTimer = Timer.periodic(
        Duration(minutes: minutes),
        (_) {
          debugPrint("LTV-WP auto tick fired");
          unawaited(fetchChannel(channelHome));
        },
      );
    } else {
      debugPrint("LTV-WP auto timer disabled");
    }
  }

  /// Apps page background auto-switch timer.
  void _rescheduleBackgroundTimer() {
    _backgroundAutoUpdateTimer?.cancel();
    _backgroundAutoUpdateTimer = null;
    if (_updateTimersSuspended) return;
    if (_settingsService.backgroundAutoUpdate) {
      final minutes = _settingsService.backgroundUpdateIntervalMinutes;
      _backgroundAutoUpdateTimer = Timer.periodic(
        Duration(minutes: minutes),
        (_) => unawaited(fetchChannel(channelApps)),
      );
    }
  }

  /// Downloads (or takes) the next image for [channel] according to its
  /// configured source and applies it. Returns true when a new image was
  /// applied. Home channel keeps the historical name [fetchRemoteWallpaper].
  Future<bool> fetchChannel(String channel) async {
    debugPrint(
        "LTV-WP fetchChannel($channel) entered, initialized=$_initialized");
    if (!_initialized) return false;
    final bytes = await _nextBytesForChannel(channel);
    debugPrint(
        "LTV-WP fetchChannel($channel) bytes=${bytes?.length ?? "null"}");
    if (bytes == null) return false;
    try {
      await _applyChannelBytes(channel, bytes);
    } catch (e) {
      debugPrint("LTV-WP fetchChannel($channel) apply FAILED: $e");
      return false;
    }
    debugPrint("LTV-WP fetchChannel($channel) applied OK");
    return true;
  }

  /// 按通道图源取下一张图的字节（不应用）。各图源的轮转下标在此推进，
  /// 与旧行为一致（下标在下载前自增，失败也会推进）。
  /// [fallbackToDefault] 仅预览（换一张）传 true：下载失败回退内置缺省图，
  /// 不让预览空转（2026-11-21 用户要求）。自动轮转/初始填充/切源取图传
  /// 缺省 false：失败返回 null → 调用方不写文件，保留上一张好图
  /// （2026-12-02 修复④：旧行为失败也用缺省图覆盖，图池 403 时会把主页
  /// 好图每分钟冲成缺省图）。
  Future<Uint8List?> _nextBytesForChannel(String channel,
      {bool fallbackToDefault = false}) async {
    switch (_channelSourceType(channel)) {
      case WALLPAPER_SOURCE_FOLDER:
        return _nextFolderBytes(channel);
      case WALLPAPER_SOURCE_BUILTIN:
        // 2026-11-13：首页「系统自带」= /wallpaper/all 分类图池；2026-11-21
        // 主题页「背景色」（apps 通道）= 同一接口的「背景色」单一类别图池；
        // 其它通道（屏保等）保留旧的打包素材轮转。
        if (channel == channelHome) {
          return _nextRemoteCategoryBytes(channel,
              fallbackToDefault: fallbackToDefault);
        }
        if (channel == channelApps) {
          return _nextRemoteCategoryBytes(channel,
              categories: const [RemoteBackgroundService.targetCategory],
              fallbackToDefault: fallbackToDefault);
        }
        return _nextBundledBytes(channel);
      case WALLPAPER_SOURCE_URL:
        return _fetchUrlBytes(channel);
      default:
        return null; // none: no automatic fetch
    }
  }

  /// Fetches the channel's next image without applying it: the bytes
  /// land in the per-channel preview buffer, shown by the settings UI until
  /// [applyPreview] is invoked. Returns true on success.
  /// 2026-11-13 起所有图源（系统自带/本地文件夹/用户自定义）统一走
  /// 「换一张=预览 → 生效=应用」两步流。
  Future<bool> fetchChannelPreview(String channel) async {
    if (!_initialized) return false;
    final bytes = await _nextBytesForChannel(channel, fallbackToDefault: true);
    if (bytes == null) return false;
    _previewBytes[channel] = bytes;
    notifyListeners();
    debugPrint(
        "WallpaperService preview: $channel buffered ${bytes.length} bytes (pending 生效)");
    return true;
  }

  /// 指定远程图池条目：点选即生效（2026-11-21 15:44 用户要求去掉两步流）。
  /// 直接下载该图并写入通道，同时持久化标识供网格「当前使用」角标。
  Future<bool> applyRemoteItem(
      String channel, RemoteBackgroundItem item) async {
    final bytes = await _downloadBytes(item.url);
    if (bytes == null) {
      debugPrint(
          "WallpaperService applyRemoteItem: $channel download FAILED url=${item.url}");
      return false;
    }
    try {
      await _applyChannelBytes(channel, bytes);
    } catch (_) {
      return false;
    }
    _previewBytes.remove(channel);
    _persistAppliedRef(channel, item.url);
    // 用户主动换图：清掉可能拦在后面的旧式「背景色」远程背景。
    await clearLegacyAppsBackgroundIfNeeded();
    notifyListeners();
    debugPrint(
        "WallpaperService preview: $channel item=${item.url} applied directly "
        "bgSource=${_remoteAppsBackground != null ? "LEGACY_REMOTE blocks!" : "apps_channel"} bgVersion=$_backgroundVersion");
    return true;
  }

  /// 通道当前生效图标识（远程 url 或本地文件路径）：直选生效时持久化到 sp，
  /// 网格据此在「当前使用的图片」上叠加标识，跨会话/重启保留（2026-11-21 用户要求）。
  static const _kAppliedRefPrefix = 'channel_applied_ref_';
  final Map<String, String> _appliedRefs = {};

  Future<void> _persistAppliedRef(String channel, String ref) async {
    _appliedRefs[channel] = ref;
    try {
      (await _prefsAsync).setString(_kAppliedRefPrefix + channel, ref);
    } catch (_) {}
  }

  /// 当前生效图标识；未加载过时异步从 sp 读取并通知刷新。
  String? appliedRefFor(String channel) {
    final v = _appliedRefs[channel];
    if (v == null) _loadAppliedRef(channel);
    return v;
  }

  Future<void> _loadAppliedRef(String channel) async {
    try {
      final p = await _prefsAsync;
      final v = p.getString(_kAppliedRefPrefix + channel);
      if (v != null && _appliedRefs[channel] != v) {
        _appliedRefs[channel] = v;
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Pending preview per channel (see [fetchChannelPreview]).
  final Map<String, Uint8List> _previewBytes = {};

  /// Preview bytes for [channel], if a preview was fetched and not yet applied.
  Uint8List? previewBytes(String channel) => _previewBytes[channel];

  /// 通道当前生效的壁纸文件（预览区「当前」态用）；文件不存在返回 null。
  FileImage? currentChannelImage(String channel) {
    final file = _channelFile(channel);
    return file.existsSync() ? FileImage(file) : null;
  }

  /// Applies the buffered preview of [channel] as its live image and clears
  /// the buffer. No-op (returns false) when there is no preview.
  Future<bool> applyPreview(String channel) async {
    final bytes = _previewBytes[channel];
    if (bytes == null) return false;
    _previewBytes.remove(channel);
    try {
      await _applyChannelBytes(channel, bytes);
    } catch (e) {
      debugPrint("WallpaperService preview: $channel apply FAILED: $e");
      return false;
    }
    debugPrint("WallpaperService preview: $channel applied to live wallpaper");
    if (channel == channelApps) {
      await clearLegacyAppsBackgroundIfNeeded();
    }
    notifyListeners();
    return true;
  }

  /// Downloads the channel's remote image and returns the bytes, or null on
  /// any network/format error (the applied image is left untouched).
  /// 2026-11-21：壁纸 URL 可达性探测（设置页「✅/❌」提示用）。
  /// 与 [_fetchUrlBytes] 同一判定：HTTP 200 + content-type 为 image/*。
  static Future<bool> probeImageUrl(String url) async {
    if (url.trim().isEmpty) return false;
    HttpClient? client;
    try {
      client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 10);
      final request = await client.getUrl(Uri.parse(url.trim()));
      final response =
          await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != HttpStatus.ok) return false;
      final contentType = response.headers.contentType;
      if (contentType == null || contentType.primaryType != "image")
        return false;
      // 拿到响应头即判定可获取，不必下载完整图片。
      await response.drain<void>();
      return true;
    } catch (_) {
      return false;
    } finally {
      client?.close();
    }
  }

  Future<Uint8List?> _fetchUrlBytes(String channel) async {
    HttpClient? client;
    try {
      var url = _channelUrl(channel);
      if (url.isEmpty) {
        // 2026-11-13：/wallpaper 缺省接口已作废；用户自定义必须显式填地址。
        return null;
      }
      client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 15);
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();

      if (response.statusCode != HttpStatus.ok) return null;
      final contentType = response.headers.contentType;
      if (contentType == null || contentType.primaryType != "image")
        return null;

      final bytesBuilder = BytesBuilder();
      await for (final chunk in response) {
        bytesBuilder.add(chunk);
      }
      final bytes = bytesBuilder.takeBytes();
      if (bytes.isEmpty) return null;
      return bytes;
    } catch (_) {
      // Keep the current image on network errors.
      return null;
    } finally {
      client?.close();
    }
  }

  Future<bool> fetchRemoteWallpaper() => fetchChannel(channelHome);

  /// 系统自带图池（/wallpaper/all）的下一张字节（不应用）；
  /// 下标在下载前推进（失败也会推进）。自动切换经 [_nextBytesForChannel]。
  /// [categories] 缺省用壁纸页勾选类别；apps 通道传固定「背景色」类别。
  Future<Uint8List?> _nextRemoteCategoryBytes(String channel,
      {List<String>? categories, bool fallbackToDefault = false}) async {
    try {
      final selected = categories ?? _settingsService.wallpaperCategories;
      final names = _remoteBackground.categoryNames;
      final pool = <RemoteBackgroundItem>[];
      // 空选 = 不使用远程图池，走缺省图（不取图）。
      for (final n in selected) {
        pool.addAll(_remoteBackground.itemsFor(n));
      }
      if (pool.isEmpty) {
        debugPrint(
            "WallpaperService builtin: pool empty (selected=$selected), clearing to default");
        // 空选 = 不用远程图池：清掉旧文件让 _updateWallpaper 回退到缺省图。
        await clearChannelImage(channel);
        return null;
      }
      final prefs = await _prefsAsync;
      final key = "channel_cat_index_$channel";
      int index = prefs.getInt(key) ?? 0;
      if (index < 0 || index >= pool.length) index = 0;
      await prefs.setInt(key, (index + 1) % pool.length);
      debugPrint(
          "WallpaperService builtin: pool=${pool.length} index=$index url=${pool[index].url}");
      final bytes = await _downloadBytes(pool[index].url);
      debugPrint(
          "WallpaperService builtin: downloaded ${bytes?.length ?? -1} bytes");
      if (bytes != null) return bytes;
      // 2026-11-21 用户要求：预览（换一张）下载失败 → 回退 app 内置缺省图，
      // 不让预览空转；2026-12-02 修复④：自动轮转/初始填充/切源失败不再回退
      // 缺省图，返回 null 保留上一张好图。
      if (fallbackToDefault) return await _defaultAssetBytes();
      debugPrint(
          "WallpaperService builtin: download failed, keep current image");
      return null;
    } catch (_) {
      if (fallbackToDefault) return await _defaultAssetBytes();
      return null;
    }
  }

  /// app 内置缺省壁纸（assets/builtin/default_wallpaper.jpg）的字节。
  Future<Uint8List?> _defaultAssetBytes() async {
    try {
      return (await rootBundle.load(defaultWallpaperAsset))
          .buffer
          .asUint8List();
    } catch (_) {
      return null;
    }
  }

  /// 下载单个图片（无鉴权头，静态资源）。失败返回 null，保留现图。
  Future<Uint8List?> _downloadBytes(String url) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
      final request = await client.getUrl(Uri.parse(url));
      final response =
          await request.close().timeout(const Duration(seconds: 40));
      if (response.statusCode != HttpStatus.ok) return null;
      final bytes = await response
          .fold<BytesBuilder>(BytesBuilder(), (b, chunk) => b..add(chunk))
          .then((b) => b.takeBytes());
      return bytes.isEmpty ? null : bytes;
    } catch (_) {
      return null;
    } finally {
      client?.close();
    }
  }

  /// Cycles to the next bundled image for [channel] and applies it.
  Future<bool> cycleBuiltin(String channel) async {
    final bytes = await _nextBundledBytes(channel);
    if (bytes == null) return false;
    await _applyChannelBytes(channel, bytes);
    return true;
  }

  /// 打包素材的下一张字节（不应用）。
  Future<Uint8List?> _nextBundledBytes(String channel) async {
    final assets = builtinAssets[channel] ?? const <String>[];
    if (assets.isEmpty) return null;
    try {
      final prefs = await _prefsAsync;
      final key = "channel_builtin_index_$channel";
      int index = prefs.getInt(key) ?? 0;
      if (index < 0 || index >= assets.length) index = 0;
      final bytes = (await rootBundle.load(assets[index])).buffer.asUint8List();
      await prefs.setInt(key, (index + 1) % assets.length);
      return bytes;
    } catch (_) {
      // Asset missing or unreadable: keep the current image.
      return null;
    }
  }

  /// Picks the next image (sorted by file name) from the channel's folder and
  /// applies it. The index is persisted so ordering continues across
  /// restarts.
  /// 本地文件夹的下一张字节（不应用）。
  Future<Uint8List?> _nextFolderBytes(String channel) async {
    try {
      final path = _channelFolderPath(channel);
      if (path.isEmpty) return null;
      final folder = Directory(path);
      if (!await folder.exists()) return null;

      final entities = await folder.list().toList();
      final images = entities
          .whereType<File>()
          .map((f) => f.path)
          .where(_isImageFile)
          .toList()
        ..sort();
      if (images.isEmpty) return null;

      final prefs = await _prefsAsync;
      final key = "channel_folder_index_$channel";
      int index = prefs.getInt(key) ?? 0;
      if (index < 0 || index >= images.length) index = 0;

      final bytes = await File(images[index]).readAsBytes();
      if (bytes.isEmpty) return null;

      await prefs.setInt(key, (index + 1) % images.length);
      return bytes;
    } catch (_) {
      // Keep the current image on any folder error.
      return null;
    }
  }

  static bool _isImageFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.bmp') ||
        lower.endsWith('.gif');
  }

  /// 本地文件夹内图片文件绝对路径（按文件名排序，应用页两列网格展示用，
  /// 2026-11-21 用户要求：文件夹源同系统自带版式，点选即生效）。
  Future<List<String>> folderImagePaths(String channel) async {
    try {
      final path = _channelFolderPath(channel);
      if (path.isEmpty) return [];
      final folder = Directory(path);
      if (!await folder.exists()) return [];
      final entities = await folder.list().toList();
      return entities
          .whereType<File>()
          .map((f) => f.path)
          .where(_isImageFile)
          .toList()
        ..sort();
    } catch (_) {
      return [];
    }
  }

  /// 应用本地文件夹内指定图片（点选即生效）：读取文件 → 直接写入通道。
  Future<bool> applyFolderImage(String channel, String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      if (bytes.isEmpty) return false;
      await _applyChannelBytes(channel, bytes);
      _persistAppliedRef(channel, path);
      // 用户主动换图：清掉可能拦在后面的旧式「背景色」远程背景。
      if (channel == channelApps) {
        await clearLegacyAppsBackgroundIfNeeded();
      }
      notifyListeners();
      debugPrint("WallpaperService preview: $channel folder=$path applied directly");
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _applyChannelBytes(String channel, Uint8List bytes) async {
    // 用户规则（2026-11-13）：下载/选择的图片像素超过 1920×1080 的，
    // 落盘前一律等比缩到该框内，加快解码与翻页显示。
    final capped = await _capImageToFullHd(bytes);
    final file = _channelFile(channel);
    await file.writeAsBytes(capped);

    // 2026-12-02：App 处于后台（系统屏保/睡屏 → hidden/paused）时 Flutter
    // 不渲染，此时若继续 evict+warm，图片纹理会塞进 GPU 缓存却永远无法释放
    // （2026-11-26 事故根因）。后台只做纯 IO：首页壁纸写好文件后同步一份到
    // channel_screensaver，native ClockScreensaverService 轮询该文件 mtime
    // 换图。这样屏保期间仍能按主页设置自动换图，又不碰 GPU 缓存。
    if (_updateTimersSuspended) {
      if (channel == channelHome) {
        try {
          await _screensaverFile.writeAsBytes(capped);
        } catch (_) {}
      }
      return;
    }

    // 先 evict 旧图，再 warm 新图（顺序反了会把刚预热的缓存清掉）。
    // 关键：首页背景走 ResizeImage(FileImage, 1920)，只 evict FileImage
    // 不够——ResizeImage 的缓存 key 不同，不清则继续显示旧图。
    await FileImage(file).evict();
    await ResizeImage(FileImage(file), width: kBackgroundDecodeWidth).evict();
    _warmImage(FileImage(file));

    if (channel == channelApps) {
      _backgroundVersion++;
      _background = FileImage(file);
    } else if (channel == channelHome) {
      _version++;
      // 直接设置 _wallpaper，不走 _updateWallpaper——后者有 callId 竞争，
      // 并发调用时 force 更新也可能被跳过导致"生效"无效果。
      _wallpaper = FileImage(file);
      _warmImage(_wallpaper!);
      notifyListeners();
      debugPrint(
          "LTV-WP home applied: version=$_version file=${file.path} bytes=${capped.length}");
      // 壁纸同时作为屏保图：复制一份到 screensaver 通道文件，
      // native ClockScreensaverService 轮询该文件的 mtime 来换图。
      try {
        await _screensaverFile.writeAsBytes(capped);
      } catch (_) {}
      return;
    }
    notifyListeners();
  }

  /// Removes the channel's image file so the page falls back to the gradient
  /// tone (apps/background channel).
  Future<void> clearChannelImage(String channel) async {
    final file = _channelFile(channel);
    if (await file.exists()) {
      await file.delete();
      await FileImage(file).evict();
      await ResizeImage(FileImage(file), width: kBackgroundDecodeWidth).evict();
    }
    if (channel == channelApps) {
      _backgroundVersion++;
      _background = null;
      notifyListeners();
    } else if (channel == channelHome) {
      _version++;
      _wallpaper = const AssetImage(defaultWallpaperAsset);
      _warmImage(_wallpaper!);
      notifyListeners();
      // 壁纸同时是屏保图：清理时同步删 screensaver 通道文件。
      try {
        if (await _screensaverFile.exists()) {
          await _screensaverFile.delete();
        }
      } catch (_) {}
    } else {
      notifyListeners();
    }
  }

  void _updateTimerState() {
    final enabled = _settingsService.timeBasedWallpaperEnabled;
    if (_updateTimersSuspended) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    if (enabled && (_timer == null || !_timer!.isActive)) {
      _timer =
          Timer.periodic(const Duration(minutes: 1), (_) => _updateWallpaper());
    } else if (!enabled && _timer != null) {
      _timer?.cancel();
      _timer = null;
    }
  }

  Future<void> _updateWallpaper({bool force = false}) async {
    final callId = ++_updateWallpaperCallCount;
    final now = DateTime.now();
    final isDay = now.hour >= 6 && now.hour < 18;
    final enabled = _settingsService.timeBasedWallpaperEnabled;

    ImageProvider? newWallpaper;

    if (enabled) {
      if (isDay && await _wallpaperDayFile.exists()) {
        newWallpaper = FileImage(_wallpaperDayFile);
      } else if (!isDay && await _wallpaperNightFile.exists()) {
        newWallpaper = FileImage(_wallpaperNightFile);
      } else if (await _wallpaperFile.exists()) {
        newWallpaper = FileImage(_wallpaperFile); // Fallback
      }
    } else {
      if (await _wallpaperFile.exists()) {
        newWallpaper = FileImage(_wallpaperFile);
      }
    }

    // 未设置任何壁纸（无文件、非昼夜模式）时使用内置缺省图，保证
    // 首装/清空选择后桌面与应用页背景有图而不是纯色渐变。
    newWallpaper ??= const AssetImage(defaultWallpaperAsset);

    if (callId == _updateWallpaperCallCount) {
      if (_wallpaper != newWallpaper || force) {
        _wallpaper = newWallpaper;
        _warmImage(newWallpaper);
        notifyListeners();
      }
    }
  }

  /// 背景图统一按此宽度解码（与 flauncher.dart 的 _pageBackground 一致）：
  /// 服务端原图可达 4K/6K，全尺寸解码秒级且无法常驻缓存；1920 宽解码毫秒级。
  static const int kBackgroundDecodeWidth = 1920;

  /// 用户规则（2026-11-13）：壁纸/背景色图片落盘前，宽或高超过
  /// 1920×1080 的等比缩到该框内（保持宽高比）。
  /// 用 codec 目标尺寸解码做缩放——不用 PictureRecorder/Canvas，
  /// recorder/canvas 内联临时对象的 native peer 会被 Finalizer 在 await
  /// 期间回收（"native peer has been collected" 崩溃，2026-11-14 实证）。
  /// 缩图失败时回退原图。
  Future<Uint8List> _capImageToFullHd(Uint8List bytes) async {
    ui.Image? img;
    try {
      final codec0 = await ui.instantiateImageCodec(bytes);
      img = (await codec0.getNextFrame()).image;
      final sw = img!.width;
      final sh = img.height;
      if (sw <= 1920 && sh <= 1080) return bytes; // finally 统一 dispose
      final scale = math.min(1920 / sw, 1080 / sh);
      final tw = math.max(1, (sw * scale).round());
      final th = math.max(1, (sh * scale).round());
      img.dispose();
      img = null;
      final codec1 = await ui.instantiateImageCodec(
        bytes,
        targetWidth: tw,
        targetHeight: th,
      );
      img = (await codec1.getNextFrame()).image;
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      if (data == null || data.lengthInBytes == 0) return bytes;
      // 复制独立副本，避免 ByteData native peer 生命周期问题。
      return Uint8List.fromList(data.buffer.asUint8List());
    } catch (e) {
      debugPrint("LTV-WP cap failed: $e");
      return bytes;
    } finally {
      img?.dispose();
    }
  }

  /// 预热背景图（1920 宽缩放版）进 [ImageCache]，避免首页↔应用页切换时
  /// 新页背景第一帧还在异步解码造成"图跟不上翻页"的滞后感。
  /// 2026-11-25 内存泄漏修复：listener 必须在首帧后移除。之前加了永不移除
  /// 的空 listener，导致每次换壁纸后旧的 ImageStreamCompleter 永远被视为
  /// "仍被监听"而不销毁——每张已换下的解码位图（1920×1080×4 ≈ 8.3MB）
  /// 被钉死在内存，壁纸自动更新开启时以 ~10MB/分钟线性堆积（实测 09:04
  /// →11:15 GL mtrack +1.56GB，与 12MB/分钟 吻合），3 小时挤爆 4GB 盒子。
  void _warmImage(ImageProvider image) {
    try {
      final ImageStream stream =
          ResizeImage(image, width: kBackgroundDecodeWidth)
              .resolve(const ImageConfiguration());
      late final ImageStreamListener listener;
      listener = ImageStreamListener(
        (_, __) => stream.removeListener(listener),
        onError: (Object error, StackTrace? stackTrace) =>
            stream.removeListener(listener),
      );
      stream.addListener(listener);
    } catch (_) {
      // 预热失败不影响功能，首次渲染时仍会正常解码。
    }
  }

  /// 加载启动时恢复「背景色」远程背景（第二页）。优先用本地缓存图片文件，
  /// 文件缺失（或拉取失败后的首次启动）时回退网络图。
  /// 2026-11-21：新背景色设置（图源下拉）启用后（backgroundSourceType !=
  /// none）不再恢复旧式远程背景，让 apps 通道文件生效。
  Future<void> _loadRemoteAppsBackground() async {
    if (_settingsService.backgroundSourceType != WALLPAPER_SOURCE_NONE) return;
    try {
      final prefs = await _prefsAsync;
      final url = prefs.getString(_prefKeyRemoteAppsBg);
      if (url != null && url.isNotEmpty) {
        _remoteAppsBackgroundUrl = url;
        _remoteAppsBackground = await _remoteAppsBackgroundProvider(url);
        _backgroundVersion++;
      }
    } catch (_) {
      // 无持久化值时忽略。
    }
  }

  /// 远程背景图：本地缓存文件存在则用文件（离线/接口失败时可用），否则网络图。
  Future<ImageProvider> _remoteAppsBackgroundProvider(String url) async {
    try {
      if (await _remoteAppsBackgroundFile.exists()) {
        return FileImage(_remoteAppsBackgroundFile);
      }
    } catch (_) {}
    return NetworkImage(url);
  }

  /// 下载所选背景图到本地缓存（remote_apps_bg），供离线/启动拉取失败时恢复。
  /// 下载全尺寸背景图，缩图落盘并返回字节。失败返回 null。
  Future<Uint8List?> _cacheRemoteAppsBackground(String url) async {
    try {
      final client = HttpClient();
      try {
        final request = await client.getUrl(Uri.parse(url));
        final response =
            await request.close().timeout(const Duration(seconds: 30));
        if (response.statusCode != 200) return null;
        final bytes = await response
            .fold<BytesBuilder>(
              BytesBuilder(),
              (b, chunk) => b..add(chunk),
            )
            .then((b) => b.takeBytes());
        if (bytes.isEmpty) return null;
        // 同一规则：超 1920×1080 落盘前缩图。
        final capped = await _capImageToFullHd(bytes);
        await _remoteAppsBackgroundFile.writeAsBytes(capped, flush: true);
        return capped;
      } finally {
        client.close();
      }
    } catch (e) {
      debugPrint("LTV-WP cacheRemoteAppsBg FAILED: $e");
      return null;
    }
  }

  /// 清除旧式「背景色」远程背景（网格选择时代的 remote_apps_bg）。
  /// 新图源设置接管后调用，保证 apps 通道文件（_background）生效。
  Future<void> _clearLegacyRemoteAppsBackground() async {
    if (_remoteAppsBackground == null && _remoteAppsBackgroundUrl == null)
      return;
    _remoteAppsBackground = null;
    _remoteAppsBackgroundUrl = null;
    try {
      final prefs = await _prefsAsync;
      await prefs.remove(_prefKeyRemoteAppsBg);
      if (await _remoteAppsBackgroundFile.exists()) {
        await _remoteAppsBackgroundFile.delete();
      }
    } catch (_) {}
    _backgroundVersion++;
    notifyListeners();
  }

  /// 用户主动换应用页背景（点网格/设数据源）时，清掉旧版「背景色」
  /// 远程背景，否则它永远优先于 apps 通道，换图已生效却不显示。
  Future<void> clearLegacyAppsBackgroundIfNeeded() async {
    if (_remoteAppsBackground == null && _remoteAppsBackgroundUrl == null) {
      return;
    }
    await _clearLegacyRemoteAppsBackground();
    debugPrint("LTV-WP: legacy remote apps bg cleared (user changed apps bg)");
  }

  /// 设置/清除第二页远程背景（主题页「背景色」选择，url 为空=恢复默认）。
  /// 选中新图时**立即**用缩略图生效（用户点选即时反馈），
  /// 全尺寸图后台下载+缩图落盘完成后自动换成本地高清版。
  Future<void> setRemoteAppsBackground(String? url,
      {String? thumbnailUrl}) async {
    final prefs = await _prefsAsync;
    if (url == null || url.isEmpty) {
      _remoteAppsBackground = null;
      _remoteAppsBackgroundUrl = null;
      await prefs.remove(_prefKeyRemoteAppsBg);
      try {
        if (await _remoteAppsBackgroundFile.exists()) {
          await _remoteAppsBackgroundFile.delete();
        }
      } catch (_) {}
      _backgroundVersion++;
      notifyListeners();
    } else {
      debugPrint(
          "LTV-WP setRemoteAppsBg: url=$url thumb=${thumbnailUrl ?? "-"}");
      _remoteAppsBackgroundUrl = url;
      await prefs.setString(_prefKeyRemoteAppsBg, url);
      // 1) 立即生效：缩略图（无则全尺寸 URL）瞬时可用。
      _remoteAppsBackground = NetworkImage(thumbnailUrl ?? url);
      _backgroundVersion++;
      notifyListeners();
      debugPrint(
          "LTV-WP setRemoteAppsBg: notified, bgVersion=$_backgroundVersion");
      // 2) 后台下载全尺寸图并落盘缓存；完成且仍选这张时换成本地文件图。
      _cacheRemoteAppsBackground(url).then((bytes) {
        debugPrint(
            "LTV-WP setRemoteAppsBg: full download bytes=${bytes?.length ?? 0}");
        // 不能用 FileImage：其缓存键是文件路径，文件内容变了缓存仍返回
        // 旧图（stale）。MemoryImage 键含字节内容，换新即新。
        if (bytes != null && _remoteAppsBackgroundUrl == url) {
          _remoteAppsBackground = MemoryImage(bytes);
          _backgroundVersion++;
          notifyListeners();
        }
      });
    }
  }

  /// Reloads the apps channel file from disk (used when its source/settings
  /// change outside of a fetch).
  Future<void> reloadBackground() async {
    if (await _appsFile.exists()) {
      _background = FileImage(_appsFile);
    } else {
      _background = null;
    }
    _backgroundVersion++;
    notifyListeners();
  }

  Future<void> pickWallpaper() async {
    await _pickAndSave(_wallpaperFile, mirrorTo: _screensaverFile);
  }

  Future<void> pickWallpaperDay() async {
    await _pickAndSave(_wallpaperDayFile);
  }

  Future<void> pickWallpaperNight() async {
    await _pickAndSave(_wallpaperNightFile);
  }

  /// Picks an image from the gallery and applies it to the apps page
  /// background channel.
  Future<void> pickBackgroundImage() async {
    await _pickAndSave(_appsFile);
    await reloadBackground();
  }

  Future<void> _pickAndSave(File targetFile, {File? mirrorTo}) async {
    if (!await _fLauncherChannel.checkForGetContentAvailability()) {
      throw NoFileExplorerException();
    }

    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      // Use stream for memory efficiency
      final readStream = pickedFile.openRead();
      final writeStream = targetFile.openWrite();
      await readStream.cast<List<int>>().pipe(writeStream);

      // Evict from cache to ensure UI updates（含 ResizeImage 包装层，同上）
      await FileImage(targetFile).evict();
      await ResizeImage(FileImage(targetFile), width: kBackgroundDecodeWidth)
          .evict();

      // mirrorTo：把同一份图复制到另一个通道文件（壁纸→屏保）。
      if (mirrorTo != null) {
        try {
          await targetFile.copy(mirrorTo.path);
        } catch (_) {}
      }

      _version++;
      // 直接设置，同 _applyChannelBytes 的理由（callId 竞争）。
      if (targetFile == _wallpaperFile) {
        _wallpaper = FileImage(targetFile);
        _warmImage(_wallpaper!);
        notifyListeners();
      } else {
        await _updateWallpaper(force: true);
      }
    }
  }

  Future<void> setGradient(FLauncherGradient fLauncherGradient) async {
    if (await _wallpaperFile.exists()) {
      await _wallpaperFile.delete();
    }

    _settingsService.setGradientUuid(fLauncherGradient.uuid);
    notifyListeners();
  }
}

class NoFileExplorerException implements Exception {}
