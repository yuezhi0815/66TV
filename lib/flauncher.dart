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
import 'dart:ui' as ui;

import 'package:flauncher/actions.dart';
import 'package:flauncher/custom_traversal_policy.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flutter/services.dart';
import 'package:flauncher/providers/launcher_state.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/apps_grid.dart';
import 'package:flauncher/widgets/category_row.dart';
import 'package:flauncher/widgets/launcher_alternative_view.dart';
import 'package:flauncher/widgets/focus_aware_app_bar.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flauncher/widgets/home_header.dart';
import 'package:flauncher/widgets/screensaver_overlay_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/widgets/douban_hot_rows.dart';
import 'package:flauncher/widgets/app_update_dialog.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flauncher/widgets/continue_watching_row.dart';
import 'package:flauncher/widgets/install/apk_install_card.dart';
import 'package:flauncher/providers/watch_next_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/douban_service.dart';
import 'package:flauncher/l10n/app_localizations.dart';

import 'models/category.dart';

class FLauncher extends StatefulWidget {
  const FLauncher({super.key});

  @override
  State<FLauncher> createState() => _FLauncherState();
}

class _FLauncherState extends State<FLauncher> with WidgetsBindingObserver {
  final GlobalKey<FocusAwareAppBarState> _appBarKey = GlobalKey();
  final GlobalKey<HomeHeaderState> _homeHeaderKey = GlobalKey();
  final ScrollController _appsScrollController = ScrollController();
  final FLauncherChannel _doubanChannel = FLauncherChannel();

  /// True while any status-bar icon has focus. Drives the expanded overlay
  /// band ([StatusBarOverlay]); the bar geometry and the body padding stay
  /// unchanged so 【时间、天气】 never moves.
  final ValueNotifier<bool> _statusBarExpanded = ValueNotifier<bool>(false);

  /// Which status-bar icon (by index) holds the focus; drives the overlay
  /// band highlight.
  final ValueNotifier<int?> _statusBarFocusIndex = ValueNotifier<int?>(null);

  /// The status bar never changes height; expansion is an overlay band.
  double get _statusBarHeight => kStatusBarCollapsedHeight;

  /// Two-page mode (settings.twoPageHomeEnabled): the home page shows the
  /// clock header and the Favorites row; pressing down reveals the apps page
  /// with all categories except Favorites.
  bool _onAppsPage = false;

  /// Time of the last home<->apps page switch. Key auto-repeat, remote
  /// double-fires, or a slow input pipeline can deliver another UP right
  /// after the switch, when the focus already sits on a card whose UP mapping
  /// goes to the settings button; such events are swallowed while they are
  /// still part of the same gesture (within the guard window and before the
  /// focus moved away from the landing card).
  DateTime? _lastPageSwitchAt;
  FocusNode? _homeLandingNode;
  void Function()? _landingCaptureListener;
  /// Marker node around the Favorites section on the home page. Lets
  /// [_onHomeKey] distinguish "down bubbled up from the Favorites row"
  /// (switch to apps page) from "down from the header/weather" (fall
  /// through to directional traversal onto the Favorites row).
  final FocusNode _favoritesFocusNode = FocusNode(debugLabel: 'favoritesSection');

  // ── 超时屏保（后台逻辑）────────────────────────────────────────────
  /// 最后一次用户输入（按键/触摸/指针）时间，空闲检测据此计时。
  DateTime _lastUserActivity = DateTime.now();
  Timer? _idleTimer;
  bool _screensaverShowing = false;

  void _trackActivityPointer(PointerEvent event) {
    _lastUserActivity = DateTime.now();
  }

  void _startIdleWatch() {
    HardwareKeyboard.instance.addHandler(_hardwareKeyActivity);
    _idleTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkIdle());
  }

  /// 全局按键监听：不消费任何按键，仅刷新活动时间（设置面板/弹窗内也生效）。
  bool _hardwareKeyActivity(KeyEvent event) {
    _lastUserActivity = DateTime.now();
    tvPhysicalKeyPressed = true;
    return false;
  }

  void _checkIdle() {
    if (_screensaverShowing || !mounted) return;
    final timeoutMinutes = context.read<SettingsService>().screensaverTimeoutMinutes;
    if (timeoutMinutes <= 0) return;
    if (DateTime.now().difference(_lastUserActivity) >= Duration(minutes: timeoutMinutes)) {
      _showScreensaver();
    }
  }

  Future<void> _showScreensaver() async {
    if (_screensaverShowing) return;
    _screensaverShowing = true;
    final navigator = context.findRootAncestorStateOfType<NavigatorState>();
    await navigator?.push(PageRouteBuilder(
      opaque: true,
      barrierDismissible: false,
      pageBuilder: (_, __, ___) => const ScreensaverOverlayPage(),
    ));
    // 退出屏保后重置计时，避免立刻再次触发。
    _lastUserActivity = DateTime.now();
    _screensaverShowing = false;
  }

  /// Bumped on every home<->apps page switch and baked into the page key, so
  /// a quick reverse toggle can never collide with the still-outgoing page
  /// inside AnimatedSwitcher.
  int _pageSwitchCount = 0;

  static const _pageSwitchGuard = Duration(milliseconds: 500);

  /// One-shot listener remembering the first real focus node after returning
  /// to the home page. Right after the switch the primary focus transiently
  /// sits on the scope itself; that is not the landing node.
  void _startLandingCapture() {
    _landingCaptureListener = () {
      final node = FocusManager.instance.primaryFocus;
      if (node == null || node is FocusScopeNode) return;
      _homeLandingNode = node;
      final listener = _landingCaptureListener;
      if (listener != null) {
        FocusManager.instance.removeListener(listener);
        _landingCaptureListener = null;
      }
    };
    FocusManager.instance.addListener(_landingCaptureListener!);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startIdleWatch();
    // 2026-11-24 用户要求：设置里关闭【热播推荐】显示时，取消豆瓣数据更新任务。
    // FLauncher 是根 State，在这里监听 SettingsService 变化并同步到 DoubanService。
    final settings = context.read<SettingsService>();
    context.read<DoubanService>().setEnabled(settings.showHotRecommendations);
    settings.addListener(_onSettingsChangedForDouban);
    // 2026-11-24 系统级安装入口：ApkInstallActivity 复制到缓存的待装 apk。
    // 启动即消费一次（覆盖冷启动路径：外部 intent → 复制完成 → 拉起 MainActivity）。
    WidgetsBinding.instance.addPostFrameCallback((_) => _consumePendingApkInstalls());
    // 2026-12-03 用户要求：启动后自检 66TV 升级（gitee releases 最新发行版）。
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAppUpdate());
  }

  // 2026-12-03 用户要求：每次启动后检查 gitee releases（shelltv/66TV）的
  // 最新发行版，比当前版本新则弹升级提示（含版本概要），同意即下载并走
  // 统一安装卡片。版本比对用 tag（如 "9"）对 versionName（如 "1.0"）拆
  // 数字段比。每次进程只查一次；任何失败静默略过，不影响启动。
  static bool _appUpdateChecked = false;

  Future<void> _checkAppUpdate() async {
    if (_appUpdateChecked) return;
    try {
      // 先让首页渲染出来再弹，不抢启动首帧。
      await Future<void>.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      _appUpdateChecked = true;
      final channel = FLauncherChannel();
      final release = await channel.fetchOwnLatestRelease();
      if (!mounted || release == null) return;
      final url = release['url']?.toString() ?? '';
      if (url.isEmpty) return;
      final tag = release['tag']?.toString() ?? '';
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      // 版本比对（2026-12-03 定）：tag 是纯整数时按构建号比 versionCode
      // （约定：发行版 tag = 目标 versionCode，如 tag 11 对应 code 11）；
      // 带小数的 tag（如 "1.1"）回退按 versionName 逐项比。
      // 注意：若发行版 tag 比新装包的 code 还大（测试资产 code 没跟上），
      // 升级后会再弹一次——属数据不一致，正常发布无此问题。
      final tagNum = int.tryParse(tag.trim());
      final bool newer;
      if (tagNum != null) {
        final code = int.tryParse(info.buildNumber);
        newer = code != null && tagNum > code;
      } else {
        final remote = parseVersionParts(tag);
        final local = parseVersionParts(info.version);
        newer = remote != null && local != null && isVersionNewer(remote, local);
      }
      if (!newer) return;
      debugPrint('[app-update] newer release: tag=$tag local=${info.version}+${info.buildNumber}');
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppUpdateDialog(
          channel: channel,
          currentVersion: info.version,
          releaseName: release['versionName']?.toString() ?? '',
          releaseTag: tag,
          notes: release['notes']?.toString() ?? '',
          url: url,
        ),
      );
    } catch (_) {}
  }

  /// 外部点 .apk 选 66TV 打开时，原生 ApkInstallActivity 把 content:// 复制到
  /// 缓存并置 pending；这里拉起统一安装卡片（与本机目录/shelltv 同一界面）。
  Future<void> _consumePendingApkInstalls() async {
    try {
      final paths = await FLauncherChannel().consumePendingApkInstall();
      if (!mounted || paths.isEmpty) return;
      for (final path in paths) {
        await showApkInstallDialog(context, path);
      }
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 最近使用排序焦点恢复：从应用返回时若"待恢复焦点"尚未被消费
    // （原焦点卡片滚出懒加载窗口被卸载、且暂停期间没有机会重建），主动重建
    // 一次让分类行重跑恢复滚动，卡片构建后消费并接管焦点。
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // 2026-11-24 热启动路径：MainActivity 已在栈时 ApkInstallActivity
        // 只往 pending 队列塞路径；回到前台拉一次弹统一安装卡片。
        _consumePendingApkInstalls();
        final appsService = context.read<AppsService>();
        if (appsService.pendingLaunchFocusPackage != null) {
          appsService.notifyListeners();
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    context.read<SettingsService>().removeListener(_onSettingsChangedForDouban);
    _statusBarExpanded.dispose();
    _statusBarFocusIndex.dispose();
    _idleTimer?.cancel();
    _favoritesFocusNode.dispose();
    HardwareKeyboard.instance.removeHandler(_hardwareKeyActivity);
    final listener = _landingCaptureListener;
    if (listener != null) {
      FocusManager.instance.removeListener(listener);
      _landingCaptureListener = null;
    }
    _appsScrollController.dispose();
    super.dispose();
  }

  /// 2026-11-24 用户要求：设置里关闭【热播推荐】显示时，取消豆瓣数据更新任务。
  void _onSettingsChangedForDouban() {
    final settings = context.read<SettingsService>();
    context.read<DoubanService>().setEnabled(settings.showHotRecommendations);
  }

  KeyEventResult _onHomeKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      // Favorites' UP goes to the clock/weather header first, not the status
      // bar (2026-11-15 用户要求). When the Douban rows are present, let the
      // geometric row-by-row traversal walk up through them instead;
      // otherwise keep the old direct jump (no rows = nothing in between).
      if (_favoritesFocusNode.hasFocus &&
          !context.read<DoubanService>().hasData) {
        _homeHeaderKey.currentState?.requestHeaderFocus();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      // Only act when the key bubbled up from the Favorites row (handled here
      // only when an app card did not consume the key, i.e. not in reordering
      // mode): move to the apps page. Down from the header/weather is NOT
      // handled here — it must reach directional focus traversal so focus
      // lands on the Favorites row instead of flipping to the apps page.
      if (!_favoritesFocusNode.hasFocus) return KeyEventResult.ignored;
      // Clear focus first so the
      // destination page's autofocus card deterministically receives focus
      // instead of the scope restoring an unrelated historical node.
      FocusManager.instance.primaryFocus?.unfocus();
      _lastPageSwitchAt = DateTime.now();
      setState(() {
        _onAppsPage = true;
        _pageSwitchCount++;
      });
      context.read<LauncherState>().setOnAppsPage(true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Listener(
    // 触摸/鼠标活动也计入屏保空闲计时。
    onPointerDown: _trackActivityPointer,
    onPointerMove: _trackActivityPointer,
    child: Actions(
    actions: <Type, Action<Intent>>{
      MoveFocusToSettingsIntent: CallbackAction<MoveFocusToSettingsIntent>(
        onInvoke: (_) {
          if (_onAppsPage) {
            // Up from the top of the apps page returns to the home page.
            // Clear focus first so the Favorites autofocus card
            // deterministically receives focus on the restored home page.
            FocusManager.instance.primaryFocus?.unfocus();
            _lastPageSwitchAt = DateTime.now();
            setState(() {
              _onAppsPage = false;
              _pageSwitchCount++;
            });
            context.read<LauncherState>().setOnAppsPage(false);
            _startLandingCapture();
          } else {
            // Swallow UP events that are still part of the same gesture as a
            // recent page switch: the key may auto-repeat or the remote may
            // double-fire, and by then the focus sits on a card whose UP
            // mapping goes to the settings button, skipping the Favorites row.
            final lastSwitch = _lastPageSwitchAt;
            final landing = _homeLandingNode;
            final current = FocusManager.instance.primaryFocus;
            if (lastSwitch != null &&
                DateTime.now().difference(lastSwitch) <= _pageSwitchGuard &&
                landing != null &&
                current == landing) {
              // Swallowed: same-gesture UP on the landing card.
            } else {
              _appBarKey.currentState?.focusSettings();
            }
          }
          return null;
        },
      ),
    },
    child: FocusTraversalGroup(
      policy: RowByRowTraversalPolicy(),
      child: Stack(
        children: [
          // In two-page mode each page carries its own background (home:
          // wallpaper; apps: background image or gradient tone) so the
          // backgrounds travel with the pages during the slide. The global
          // layer is still drawn underneath so the strip behind the app bar
          // shows the wallpaper instead of a black band.
          RepaintBoundary(
            child: Consumer<WallpaperService>(
              builder: (context, wallpaperService, __) => _wallpaper(context, wallpaperService)
            ),
          ),
          Consumer<LauncherState>(
            builder: (_, state, child) => Visibility(
              child: child!,
              replacement: const Center(
                child: AlternativeLauncherView()
              ),
              visible: state.launcherVisible
            ),
            // Scaffold 在 build 时读取 appBar.preferredSize 并缓存为槽位高度：
            // 状态栏聚焦展开（56→104dp）时必须让 Scaffold 重建，否则 body
            // 从旧槽位起画，展开的 caption 被覆盖裁半（2026-11-16 用户反馈）。
            child: AnimatedBuilder(
              animation: Listenable.merge(
                  [_statusBarExpanded, _statusBarFocusIndex]),
              builder: (context, _) => Scaffold(
              backgroundColor: Colors.transparent,
              // 让壁纸铺满到屏幕顶（状态栏位置），否则顶栏区域透出窗口底色，
              // 看起来像一条带子把壁纸割裂开。
              extendBodyBehindAppBar: true,
              // 状态栏右上角不再显示日期时间（2026-11-13 用户要求删除）。
              appBar: FocusAwareAppBar(
                  key: _appBarKey,
                  expandedNotifier: _statusBarExpanded,
                  focusIndexNotifier: _statusBarFocusIndex),
              body: Consumer<AppsService>(
                  builder: (context, appsService, _) {
                    if (appsService.initialized) {
                      _scheduleAppImagePrecache(appsService);
                      return Selector<WatchNextService, bool>(
                        selector: (_, watchNext) => watchNext.programs.isNotEmpty,
                        builder: (context, hasContinuingPrograms, _) =>
                            Selector<SettingsService, ({bool show, int order, bool twoPage})>(
                              selector: (_, settings) => (
                                show: settings.showContinueWatching,
                                order: settings.continueWatchingOrder,
                                twoPage: settings.twoPageHomeEnabled,
                              ),
                              builder: (context, cwSettings, _) =>
                                  cwSettings.twoPage
                                      ? _buildTwoPageBody(
                                          context,
                                          appsService,
                                          continueWatchingActive:
                                              cwSettings.show && hasContinuingPrograms,
                                          continueWatchingOrder: cwSettings.order,
                                        )
                                      : Padding(
                                          padding: EdgeInsets.fromLTRB(16, 16 + _statusBarHeight, 16, 0),
                                          child: SingleChildScrollView(
                                            physics: const ClampingScrollPhysics(),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // 单页首页：时钟卡由 DoubanHotRows 的
                                                // header 参数承载，与右侧海报同行。
                                                DoubanHotRows(
                                                  channel: _doubanChannel,
                                                  header: _homeHeader(context),
                                                ),
                                                const SizedBox(height: 10),
                                                _sections(
                                                    appsService.launcherSections,
                                                    continueWatchingActive:
                                                        cwSettings.show &&
                                                            hasContinuingPrograms,
                                                    continueWatchingOrder:
                                                        cwSettings.order),
                                              ],
                                            ),
                                          ),
                                        ),
                            ),
                    );
                  }
                  else {
                    return _emptyState(context);
                  }
                }
              )
            )
              ),
          ),
          // 2026-11-23：收藏行钉在屏幕底边，与【热播推荐】开关无关。
          // 不能放进 home 的 Column（Spacer 推底）：盒上 Scaffold body
          // 实际拿不到满高（底部 ~175px 区域 body 画不到），收藏行底部
          // 悬空；顶层 Stack 是根级、确定满高，anchor 到这里。仅双页
          // 首页模式；单页模式的收藏在滚动列表内，不重复钉底。
          Consumer<LauncherState>(
            builder: (context, state, __) {
              if (!state.launcherVisible || _onAppsPage) {
                return const SizedBox.shrink();
              }
              final twoPage = context.select<SettingsService, bool>(
                  (s) => s.twoPageHomeEnabled);
              if (!twoPage) return const SizedBox.shrink();
              // Consumer（而非 context.read）：AppsService 初始化完成会
              // notifyListeners，钉底的收藏行必须随之重建——context.read
              // 不订阅，initialized 翻转后 dock 永远 shrink（2026-11-23 实测）。
              return Consumer<AppsService>(
                builder: (context, appsService, _) {
              if (!appsService.initialized) return const SizedBox.shrink();
              Category? favorites;
              for (final section in appsService.launcherSections) {
                if (section is Category && section.name == 'Favorites') {
                  favorites = section;
                  break;
                }
              }
              favorites ??= appsService.launcherSections
                      .whereType<Category>()
                      .isEmpty
                  ? null
                  : appsService.launcherSections.whereType<Category>().first;
              if (favorites == null) return const SizedBox.shrink();
              return Positioned(
                left: 16,
                right: 16,
                bottom: 0,
                child: Focus(
                  canRequestFocus: false,
                  onKeyEvent: _onHomeKey,
                  child: Focus(
                    // Marker only: never takes focus itself, but lets
                    // _onHomeKey tell Favorites-originated keys apart
                    // from header/weather keys.
                    canRequestFocus: false,
                    focusNode: _favoritesFocusNode,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildSectionWidgets(
                        appsService.launcherSections,
                        onlyCategory: favorites,
                      ),
                    ),
                  ),
                ),
              );
                },
              );
            },
          ),
          // 2026-11-16：状态栏聚焦不再弹 overlay 带，同一行图标常驻，仅
          // 背景变半透明（见 FocusAwareAppBar），无需内容层之上的覆盖物。
        ]
      )
    ),
    ),
  );

  /// Clock + weather card, sized to hug its content (no forced height).
  /// The home page pins the Favorites row to the bottom via a Spacer.
  /// 2026-11-18：可由 设置→状态栏→【天气】 关闭（缺省开）。
  /// 时钟卡隐藏时返回 null（不是 SizedBox.shrink），DoubanHotRows
  /// 据此省略 16px 间隔，电影行与电视剧行左边对齐。
  Widget? _homeHeader(BuildContext context) {
    final show = context.select<SettingsService, bool>((s) => s.showHomeHeader);
    return show ? HomeHeader(key: _homeHeaderKey) : null;
  }

  // ---------------------------------------------------------------------------
  // App image precaching (2026-11-17 切页图标重载治理)
  //
  // 成品缓存命中只能让首帧拿到 provider；Image 首次 resolve 仍要解码。
  // 切页时整页几十个 Image 同时新建，若 decoded 图不在 ImageCache 就要
  // 现场解码 → 图标逐个蹦出来。启动后 + 包变更后把全部可见应用的
  // provider 喂给 precacheImage，让解码提前发生在后台。
  // ---------------------------------------------------------------------------
  bool _appImagePrecacheScheduled = false;
  bool _appImageInvalidationHooked = false;

  void _scheduleAppImagePrecache(AppsService appsService) {
    if (_appImagePrecacheScheduled) return;
    _appImagePrecacheScheduled = true;

    if (!_appImageInvalidationHooked) {
      _appImageInvalidationHooked = true;
      appsService.onAppImageInvalidated = (packageName) => _precacheOne(appsService, packageName);
    }

    for (final app in appsService.applications) {
      if (app.hidden) continue;
      _precacheOne(appsService, app.packageName);
    }
  }

  void _precacheOne(AppsService appsService, String packageName) {
    appsService.getAppImage(packageName).then((record) {
      if (!mounted) return;
      precacheImage(record.$2, context);
    }).catchError((_) {});
  }

  /// Builds the two-page home: page 1 shows the clock header and the
  /// Favorites row; pressing down slides to page 2, a scrollable list of all
  /// categories except Favorites. The pages are swapped with an
  /// AnimatedSwitcher so the whole sheet (including each page's own
  /// background) travels vertically, like the reference animation.
  Widget _buildTwoPageBody(
    BuildContext context,
    AppsService appsService, {
    bool continueWatchingActive = false,
    int continueWatchingOrder = 0,
  }) {
    // 收藏行已从本方法移到顶层 Stack 钉底（见 build 里的注释）；
    // 这里仍需找出收藏分类，供 apps 页 excludeCategory 排除。
    Category? favorites;
    for (final section in appsService.launcherSections) {
      if (section is Category && section.name == 'Favorites') {
        favorites = section;
        break;
      }
    }
    favorites ??= appsService.launcherSections.whereType<Category>().isEmpty
        ? null
        : appsService.launcherSections.whereType<Category>().first;

    final homePage = Stack(
      fit: StackFit.expand,
      children: [
        Consumer<WallpaperService>(
          builder: (context, wallpaperService, __) => _pageBackground(
            context,
            image: wallpaperService.wallpaper,
            version: wallpaperService.version,
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16 + _statusBarHeight, 16, 0),
          child: Focus(
            // Never takes focus itself; only intercepts arrow keys bubbling up
            // from the home page (header / Douban rows) — Favorites keys are
            // intercepted by the dock's own Focus below (2026-11-23).
            canRequestFocus: false,
            onKeyEvent: _onHomeKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 双页首页：时钟卡居左、右侧 3 张海报；下方 5 张通栏
                // （2026-11-22 当贝式布局）。
                DoubanHotRows(channel: _doubanChannel, fill: true, header: _homeHeader(context)),
                // 豆瓣区 flex:2 vs Spacer flex:1（2026-11-22 修正：原 flex:1
                // 平分导致两行总高 150 超过所得 ~145，电影行被裁）。
                const Spacer(flex: 1),
              ],
            ),
          ),
        ),
      ],
    );

    final appsPage = Stack(
      fit: StackFit.expand,
      children: [
        Consumer<WallpaperService>(
          builder: (context, wallpaperService, __) => _pageBackground(
            context,
            image: wallpaperService.appsBackground,
            version: wallpaperService.backgroundVersion,
            allowBlur: false,
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16 + _statusBarHeight, 16, 0),
          child: SingleChildScrollView(
            controller: _appsScrollController,
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildSectionWidgets(
                appsService.launcherSections,
                continueWatchingActive: continueWatchingActive,
                continueWatchingOrder: continueWatchingOrder,
                excludeCategory: favorites,
              ),
            ),
          ),
        ),
      ],
    );

    return AnimatedSwitcher(
      // 过场宜短：背景图已预热，页面滑入即可见，避免"图慢于页"的滞后感。
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeInOutCubic,
      switchOutCurve: Curves.easeInOutCubic,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        fit: StackFit.expand,
        children: [...previousChildren, if (currentChild != null) currentChild],
      ),
      transitionBuilder: (child, animation) {
        // Direction of travel for the sheet: to the apps page everything
        // moves up, back to home everything moves down.
        final key = child.key;
        final isApps = key is ValueKey<String> && key.value.startsWith('apps');
        final bool incoming = isApps == _onAppsPage;
        final Offset away = incoming
            ? (_onAppsPage ? const Offset(0, 1) : const Offset(0, -1))
            : (_onAppsPage ? const Offset(0, -1) : const Offset(0, 1));
        return SlideTransition(
          position: Tween<Offset>(begin: away, end: Offset.zero).animate(animation),
          child: child,
        );
      },
      child: KeyedSubtree(
        key: ValueKey('${_onAppsPage ? "apps" : "home"}_$_pageSwitchCount'),
        child: _onAppsPage ? appsPage : homePage,
      ),
    );
  }

  Widget _sections(
    List<LauncherSection> sections, {
    bool continueWatchingActive = false,
    int continueWatchingOrder = 0,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _buildSectionWidgets(
          sections,
          continueWatchingActive: continueWatchingActive,
          continueWatchingOrder: continueWatchingOrder,
        ),
      );

  List<Widget> _buildSectionWidgets(
    List<LauncherSection> sections, {
    bool continueWatchingActive = false,
    int continueWatchingOrder = 0,
    Category? onlyCategory,
    Category? excludeCategory,
  }) {
    List<Widget> children = [];
    bool firstCategoryFound = false;
    bool cwInserted = false;

    int sectionIdx = 0;
    for (var section in sections) {
      if (continueWatchingActive && !cwInserted && sectionIdx == continueWatchingOrder) {
        final bool isFirstSection = !firstCategoryFound;
        children.add(ContinueWatchingRow(isFirstSection: isFirstSection));
        cwInserted = true;
        // NOTE: intentionally NOT setting firstCategoryFound here. The
        // continue-watching row is not a category; consuming the flag here
        // demotes the first real category (TV Apps), disabling its
        // top-row up-navigation (handleUpNavigationToSettings).
      }

      final Key sectionKey = Key(section.id.toString());

      if (section is LauncherSpacer) {
        if (onlyCategory == null && excludeCategory == null) {
          children.add(SizedBox(key: sectionKey, height: section.height.toDouble()));
        }
        sectionIdx++;
        continue;
      }

      Category category = section as Category;

      if (onlyCategory != null && category.id != onlyCategory.id) {
        sectionIdx++;
        continue;
      }
      if (excludeCategory != null && category.id == excludeCategory.id) {
        sectionIdx++;
        continue;
      }

      // Pass isFirstSection only to the first category found
      bool isFirstSection = !firstCategoryFound;
      if (isFirstSection) firstCategoryFound = true;

      Widget categoryWidget;

      switch (category.type) {
        case CategoryType.row:
          categoryWidget = CategoryRow(
              key: sectionKey,
              category: category,
              applications: category.applications,
              isFirstSection: isFirstSection
          );
          break;
        case CategoryType.grid:
          categoryWidget = AppsGrid(
              key: sectionKey,
              category: category,
              applications: category.applications,
              isFirstSection: isFirstSection
          );
          break;
      }

      // 2026-11-16 用户原则：行布局纵向间距与行高成正比（行越高间距越大）。
      // 以 rowHeight=140（收藏）配 8dp/侧为基准，按行高线性缩放；网格保持 8。
      final double vPad = category.type == CategoryType.row
          ? category.rowHeight / 17.5
          : 8.0;
      children.add(Padding(
          padding: EdgeInsets.symmetric(vertical: vPad),
          child: categoryWidget
      ));
      sectionIdx++;
    }

    if (continueWatchingActive && !cwInserted && onlyCategory == null) {
      final bool isFirstSection = !firstCategoryFound;
      children.add(ContinueWatchingRow(isFirstSection: isFirstSection));
      cwInserted = true;
      firstCategoryFound = true;
    }

    return children;
  }

  Widget _wallpaper(BuildContext context, WallpaperService wallpaperService) =>
      _pageBackground(
        context,
        image: wallpaperService.wallpaper,
        version: wallpaperService.version,
      );

  WallpaperService wallpaperServiceFrom(BuildContext context) =>
      context.read<WallpaperService>();

  /// Full-bleed page background: the channel image (crossfaded on change)
  /// over the gradient tone fallback, plus a darkening gradient so the app
  /// bar and cards stay readable. Used per page in two-page mode and as the
  /// single global layer otherwise.
  /// 2026-12-02 用户要求：模糊处理只对首页生效，应用页背景不模糊。
  Widget _pageBackground(BuildContext context, {required ImageProvider? image, required int version, bool allowBlur = true}) {
    // 服务端原图可能是 4K/6K，直接解码要 1-3 秒且超过图片缓存上限导致
    // 每次翻页重复解码（首页⇄App页切换滞后的主因）。按 1920 宽解码：
    // 内存 9.8MB/张，解码毫秒级，缓存常驻。ResizeImage 在解码端做
    // 缩放，成本随输出尺寸走，不按原图像素走。
    // NetworkImage 不包 ResizeImage：背景色网格的磁贴已把同 key 的解码图
    // 留在图片缓存里，直查缓存可"选中即显"；包 ResizeImage 会换缓存 key
    // 重新走网络，把秒显退化成等下载。
    final ImageProvider? decoded = image == null
        ? null
        : (image is NetworkImage
            ? image
            : ResizeImage(image, width: WallpaperService.kBackgroundDecodeWidth));
    // 壁纸毛玻璃（壁纸设置页「模糊处理」0-5 级，0 = 不处理）。只模糊图片
    // 层，上方压暗渐变保持锐利以保证文字可读。
    final int blurLevel = allowBlur
        ? context.select<SettingsService, int>((s) => s.wallpaperBlurLevel)
        : 0;
    final double blurSigma = blurLevel * 4.0;
    final Widget wallpaperFader = _WallpaperFader(
          image: decoded,
          // FileImage equality only compares the file path, so a new image
          // written to the same file would not be detected as a change: the
          // service's version is the actual change signal.
          version: version,
          fallback: Container(
            key: const Key("background"),
            decoration: BoxDecoration(
              gradient: wallpaperServiceFrom(context).gradient.gradient,
            ),
          ),
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        blurLevel > 0
            ? ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: wallpaperFader,
              )
            : wallpaperFader,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                // 顶部压暗尽量轻，避免在状态栏位置把壁纸"割裂"成一条带；
                // 底部保留较多压暗保证应用行文字可读。
                Colors.black.withOpacity(0.16),
                Colors.black.withOpacity(0.05),
                Colors.black.withOpacity(0.40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(localizations.loading, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

/// Crossfades between wallpaper images: when the wallpaper changes, the new
/// image fades in on top of the previous one instead of an abrupt swap.
class _WallpaperFader extends StatefulWidget {
  final ImageProvider? image;
  final int version;
  final Widget fallback;

  const _WallpaperFader({required this.image, required this.version, required this.fallback});

  @override
  State<_WallpaperFader> createState() => _WallpaperFaderState();
}

class _WallpaperFaderState extends State<_WallpaperFader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  ImageProvider? _base;
  ImageProvider? _overlay;

  /// 淡入完成后：新图先以不透明形式垫在底层重载期间，避免 FileImage
  /// 同路径缓存导致底层回跳旧图（旧→新→旧→新闪烁的根因）。
  ImageProvider? _settling;

  /// Bumped when the base image changes, so the base [Image] element is
  /// recreated and reloads the wallpaper file fresh (old decode evicted).
  int _baseEpoch = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      // 稍拉长并用 easeInOut：两端减速，视觉上更柔，不突兀
      duration: const Duration(milliseconds: 1200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {
            // 淡入完成后主动驱逐上一张壁纸的解码缓存：单张替换型壁纸，
            // 旧图永远不会再看第二眼，留在 LRU 里纯属白占内存
            // （实测每分钟换一张时滞留 ~0.38GB，2026-11-25 db 盒）。
            // 关键：壁纸永远写到同一个文件路径，FileImage 相等性只比路径，
            // 同一个 provider key 下缓存的是旧图解码结果。完成后必须
            // ① 驱逐旧解码缓存 ② 重建 base Image 元素重新解码文件。
            // 但重建后首帧是异步的，若同时撤掉 overlay 会闪回旧图——
            // 所以把新图以 _settling（不透明）垫在上面，等 base 的
            // frameBuilder 报告新帧就绪后再撤，全程无空帧。
            // 注意：这里绝不能 evict —— 新旧图 provider 相等（同一文件路径），
            // evict 会把正在显示的新图解码缓存一并清掉 → 黑屏一闪。
            // 旧图内存回收由 service 在写入新文件前统一 evict 完成。
            // 2026-12-03：删除原 assert(oldBase == _base) —— 完成时 _base
            // 被有意改成 _overlay，新旧图不同，断言每次都误报（debug 专属）。
            _settling = _overlay;
            _base = _overlay;
            _baseEpoch++;
            _overlay = null;
          });
        }
      });
    _base = widget.image;
  }

  @override
  void didUpdateWidget(_WallpaperFader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.version != oldWidget.version) {
      debugPrint("LTV-WP fader: version ${oldWidget.version} -> ${widget.version}");
      if (widget.image == null) {
        _controller.stop();
        setState(() {
          _base = null;
          _overlay = null;
          _settling = null;
        });
      } else {
        setState(() => _overlay = widget.image);
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_overlay == null && _base == null && _settling == null) {
      return widget.fallback;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_base != null)
          Image(
            key: ValueKey("wallpaper_$_baseEpoch"),
            image: _base!,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => widget.fallback,
            // base 的新帧解出来了才能撤掉 _settling（两张是同一张新图，
            // 撤的瞬间视觉无变化）。
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (frame != null && _settling != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  setState(() => _settling = null);
                });
              }
              return child;
            },
          )
        else
          widget.fallback,
        if (_settling != null)
          Image(
            image: _settling!,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        if (_overlay != null)
          FadeTransition(
            opacity: CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
            // 新图加载失败：透明占位，过渡完成后回退保持旧图。
            child: Image(
              image: _overlay!,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
      ],
    );
  }
}
