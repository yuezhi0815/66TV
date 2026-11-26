/*
 * APK 安装器面板（2026-11-15）
 * 入口：首页状态栏安装图标。
 * 流程：本机目录 / 局域网推送 → 确认页（应用信息+权限）→ session API 安装
 *       → 自家结果页（成功/失败+原因）。
 */

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/backup_service.dart';
import 'package:flauncher/providers/install_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flauncher/widgets/side_panel_dialog.dart';
import 'package:flauncher/widgets/install/apk_install_card.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

class InstallPanel extends StatefulWidget {
  /// 2026-11-18 备份管理「导出」按钮直达局域网推送页用；null=默认首页。
  final String? initialRoute;
  /// 2026-11-18 从设置面板内嵌打开（备份与恢复→局域网推送）时传 false，
  /// 去掉内层面板边框，避免两层边框叠画。
  final bool showBorder;

  const InstallPanel({Key? key, this.initialRoute, this.showBorder = true})
      : super(key: key);

  @override
  State<InstallPanel> createState() => _InstallPanelState();
}

class _InstallPanelState extends State<InstallPanel> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = _navigatorKey.currentState;
        if (navigator != null && await navigator.maybePop()) {
          return;
        }
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black.withOpacity(0.70),
        body: Stack(
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(color: Colors.transparent),
            ),
            SidePanelDialog(
              width: 340,
              isRightSide: false,
              showBorder: widget.showBorder,
              child: ChangeNotifierProvider<InstallService>.value(
                // 2026-11-18 复用 main.dart 全局实例（备份下载共用同一服务器）
                value: context.read<InstallService>(),
                child: Navigator(
                  key: _navigatorKey,
                  initialRoute: widget.initialRoute ?? InstallHomePage.routeName,
                  onGenerateRoute: (settings) {
                    switch (settings.name) {
                      case InstallHomePage.routeName:
                        return _FastPageRoute(builder: (_) => const InstallHomePage());
                      case LocalBrowserPage.routeName:
                        return _FastPageRoute(builder: (_) => const LocalBrowserPage());
                      case PushPage.routeName:
                        return _FastPageRoute(builder: (_) => const PushPage());
                      case SystemAppsPage.routeName:
                        return _FastPageRoute(builder: (_) => const SystemAppsPage());
                      // 2026-11-24 统一安装卡片（apk_install_card.dart）：确认/进度/结果
                      // 三页删除，安装入口全部改 showApkInstallDialog（rootNavigator 全屏）。
                      // 2026-11-18 局域网推送上传备份文件（非 .apk）→ 恢复确认页。
                      case BackupRestoreConfirmPage.routeName:
                        return _FastPageRoute(
                            builder: (_) => BackupRestoreConfirmPage(path: settings.arguments as String));
                      default:
                        throw ArgumentError.value(settings.name, "settings.name", "Route not supported.");
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FastPageRoute<T> extends PageRouteBuilder<T> {
  _FastPageRoute({required Widget Function(BuildContext) builder})
      : super(
          pageBuilder: (context, _, __) => builder(context),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        );
}

String formatBytes(int bytes) {
  if (bytes >= 1 << 30) return "${(bytes / (1 << 30)).toStringAsFixed(2)} GB";
  if (bytes >= 1 << 20) return "${(bytes / (1 << 20)).toStringAsFixed(1)} MB";
  if (bytes >= 1 << 10) return "${(bytes / (1 << 10)).toStringAsFixed(0)} KB";
  return "$bytes B";
}

// ============ 首页：两个入口 ============

class InstallHomePage extends StatefulWidget {
  static const String routeName = "install_home";

  const InstallHomePage({super.key});

  @override
  State<InstallHomePage> createState() => _InstallHomePageState();
}

class _InstallHomePageState extends State<InstallHomePage>
    with WidgetsBindingObserver {
  bool? _canInstall;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 2026-11-19 修复：「去开启」用 startActivity 拉起系统设置页，await 在设置页
  // 刚覆盖时即返回，post-await 重查仍读的是旧状态；用户授权返回后横幅不刷新。
  // 改为监听生命周期：resume 时重查（覆盖设置页返回/其他途径授权的场景）。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkPermission();
  }

  Future<void> _checkPermission() async {
    final can = await context.read<InstallService>().canInstallPackages();
    if (mounted) setState(() => _canInstall = can);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(localizations.installTitle, style: theme.textTheme.titleLarge),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (_canInstall == false)
                  // 2026-11-18 窄面板（340）下行宽吃紧：去掉 leading 图标换行宽。
                  FocusableSettingsTile(
                    title: Text(localizations.unknownSourcesWarning,
                        maxLines: 1,
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.orange)),
                    trailing: Text(localizations.openSettingsAction),
                    onPressed: () async {
                      await context.read<InstallService>().openUnknownSourcesSettings();
                      // 从设置返回后重新检查
                      _checkPermission();
                    },
                  ),
                FocusableSettingsTile(
                  autofocus: true,
                  leading: const Icon(Icons.folder_outlined),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(localizations.installLocal, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 2),
                      Text(localizations.installLocalDesc,
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54)),
                    ],
                  ),
                  onPressed: () => Navigator.of(context).pushNamed(LocalBrowserPage.routeName),
                ),
                FocusableSettingsTile(
                  leading: const Icon(Icons.cloud_download_outlined),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(localizations.systemApps, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 2),
                      Text(localizations.systemAppsDesc,
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54)),
                    ],
                  ),
                  onPressed: () => Navigator.of(context).pushNamed(SystemAppsPage.routeName),
                ),
                FocusableSettingsTile(
                  leading: const Icon(Icons.upload_file),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(localizations.installPush, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 2),
                      Text(localizations.installPushDesc,
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54)),
                    ],
                  ),
                  onPressed: () => Navigator.of(context).pushNamed(PushPage.routeName),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============ 本机目录浏览 ============

class LocalBrowserPage extends StatefulWidget {
  static const String routeName = "install_local";

  const LocalBrowserPage({super.key});

  @override
  State<LocalBrowserPage> createState() => _LocalBrowserPageState();
}

class _LocalBrowserPageState extends State<LocalBrowserPage> with WidgetsBindingObserver {
  String _path = "/storage";
  List<Map<dynamic, dynamic>> _entries = [];
  bool _loading = true;
  // 2026-11-15 存储访问门：targetSdk35 下未授权 MANAGE_EXTERNAL_STORAGE 时
  // FUSE 只给看目录不给看文件（Mbox 实测），进根目录先验权，没授权显示引导页。
  bool _needStorageAccess = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 从系统设置（授权页）返回时重验
    if (state == AppLifecycleState.resumed && _atRoot) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    if (_atRoot) {
      final ok = await context.read<InstallService>().canReadExternalStorage();
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _needStorageAccess = true;
          _entries = [];
          _loading = false;
        });
        return;
      }
      _needStorageAccess = false;
    }
    final entries = await context.read<InstallService>().listFiles(_path);
    if (mounted) {
      setState(() {
        _entries = entries;
        _loading = false;
      });
    }
  }

  bool get _atRoot => _path == "/storage" || _path == "/sdcard";

  // 2026-11-15 进入目录后首条目自动对焦（有上级目录时上级目录占 autofocus）
  List<Map<dynamic, dynamic>> entriesWithAutoFocus(List<Map<dynamic, dynamic>> entries) {
    if (entries.isEmpty || !_atRoot) return entries;
    final first = Map<dynamic, dynamic>.from(entries.first);
    first["__autofocus"] = true;
    return [first, ...entries.skip(1)];
  }

  void _goUp() {
    if (_atRoot) return;
    final parent = File(_path).parent.path;
    setState(() => _path = parent.isEmpty ? "/storage" : parent);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(localizations.installLocal, style: theme.textTheme.titleLarge),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(_path, style: theme.textTheme.bodySmall?.copyWith(color: Colors.white38)),
        ),
        const Divider(),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _needStorageAccess && _atRoot
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.sd_storage_outlined, size: 48, color: Colors.white38),
                          const SizedBox(height: 12),
                          Text(localizations.installStorageAccessRequired,
                              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                          const SizedBox(height: 16),
                          FilledButton(
                            autofocus: true,
                            onPressed: () async {
                              final granted =
                                  await context.read<InstallService>().grantStorageAccess();
                              // 运行时权限即时授权成功 → 立刻刷新出列表；
                              // 走设置页的路径返回 false，靠 lifecycle resume 重验。
                              if (granted == true && mounted) _load();
                            },
                            child: Text(localizations.installGrantAccess),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                  children: [
                    // 2026-11-15 进入目录后焦点落在首条目，避免遥控无响应假象
                    if (!_atRoot)
                      FocusableSettingsTile(
                        autofocus: true,
                        leading: const Icon(Icons.arrow_upward),
                        title: Text(localizations.parentDirectory, style: theme.textTheme.bodyMedium),
                        onPressed: _goUp,
                      ),
                    if (!_loading && _entries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                            child: Text(localizations.emptyDirectory,
                                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white38))),
                      ),
                    for (final entry in entriesWithAutoFocus(_entries))
                      FocusableSettingsTile(
                        autofocus: entry["__autofocus"] == true,
                        leading: Icon(entry["isDir"] == true ? Icons.folder_outlined : Icons.android),
                        title: Text(entry["name"] as String, style: theme.textTheme.bodyMedium),
                        trailing: entry["isDir"] == true
                            ? null
                            : Text(formatBytes((entry["size"] as num?)?.toInt() ?? 0),
                                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54)),
                        onPressed: () {
                          if (entry["isDir"] == true) {
                            setState(() => _path = entry["path"] as String);
                            _load();
                          } else {
                            // 2026-11-24 统一安装卡片（rootNavigator 全屏弹层）。
                            showApkInstallDialog(context, entry["path"] as String);
                          }
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ============ 局域网推送 ============

class PushPage extends StatefulWidget {
  static const String routeName = "install_push";

  const PushPage({super.key});

  @override
  State<PushPage> createState() => _PushPageState();
}

class _PushPageState extends State<PushPage> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InstallService>().startServer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final service = context.watch<InstallService>();

    final received = service.receivedApkPath;
    if (received != null && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!received.toLowerCase().endsWith('.apk')) {
          // 备份文件（.json）→ 恢复确认页（内层面板路由）。
          Navigator.of(context)
              .pushNamed(BackupRestoreConfirmPage.routeName, arguments: received)
              .then((_) {
            context.read<InstallService>().consumeReceivedApk();
            if (mounted) setState(() => _navigated = false);
          });
          return;
        }
        // 2026-11-24 统一安装卡片（rootNavigator 全屏弹层）。
        showApkInstallDialog(context, received).then((_) {
          context.read<InstallService>().consumeReceivedApk();
          if (mounted) setState(() => _navigated = false);
        });
      });
    }

    return Column(
      children: [
        Text(localizations.installPush, style: theme.textTheme.titleLarge),
        const Divider(),
        Expanded(
          child: service.lastError != null
              ? Center(
                  child: Text(localizations.pushFailedTitle,
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.redAccent)),
                )
              : service.serverUrl == null
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(localizations.pushUrlTitle, style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(service.serverUrl!,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(color: Theme.of(context).colorScheme.primary)),
                          ),
                          const SizedBox(height: 8),
                          Text(localizations.pushHintSameLan,
                              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white38)),
                          const SizedBox(height: 24),
                          if (service.receiving) ...[
                            Text(
                                "${localizations.pushReceiving} ${formatBytes(service.receivedBytes)}"
                                "${service.totalBytes != null ? " / ${formatBytes(service.totalBytes!)}" : ""}",
                                style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: service.totalBytes != null && service.totalBytes! > 0
                                  ? service.receivedBytes / service.totalBytes!
                                  : null,
                            ),
                          ] else
                            Text(localizations.pushWaiting,
                                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white54)),
                        ],
                      ),
                    ),
        ),
      ],
    );
  }
}

// 2026-11-24 确认页 / 进度页 / 结果页已删除：统一走
// apk_install_card.dart 的 showApkInstallDialog（rootNavigator 全屏卡片，
// 内含 loading/confirm/installing/done 四态，安装流程与旧三页一致）。

// ============ 系统自带应用（服务器推荐列表，2026-11-18 用户要求） ============
// 数据接口：GET {origin}/apks/all，Header id=base64(deviceId)。
// 列表项点按 → 下载到临时目录 → 走统一确认页安装流程。

class SystemAppsPage extends StatefulWidget {
  static const String routeName = "install_system_apps";

  const SystemAppsPage({super.key});

  @override
  State<SystemAppsPage> createState() => _SystemAppsPageState();
}

class _SystemAppsPageState extends State<SystemAppsPage> {
  static const String _apiUrl = "http://hellovpn.cn:12345/tvbox/tvbox/apks/all";

  List<dynamic>? _items;
  String? _error;
  int? _downloading;
  int _received = 0;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _cleanLeftovers();
    _load();
  }

  /// 清理上次下载留下的 apk：缓存目录系统只在存储紧张时才回收，不可靠；
  /// 此目录下的 .apk 全部来自本功能，进入页面即清（确认页/安装进程只
  /// 依赖本次新下载的文件）。
  Future<void> _cleanLeftovers() async {
    try {
      final dir = await getTemporaryDirectory();
      await for (final f in dir.list()) {
        if (f is File && f.path.toLowerCase().endsWith(".apk")) {
          await f.delete();
        }
      }
    } catch (_) {}
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _items = null;
    });
    try {
      final deviceId = await FLauncherChannel().getDeviceId() ?? "ltvlauncher";
      final encodedId = base64Encode(utf8.encode(deviceId));
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
      final request = await client.getUrl(Uri.parse(_apiUrl));
      request.headers.set("id", encodedId);
      final response =
          await request.close().timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw StateError("HTTP ${response.statusCode}");
      }
      final body = await response.transform(utf8.decoder).join();
      client.close();
      final list = (json.decode(body) as List<dynamic>);
      // 服务器列表可能含重复项，按文件名去重。
      final seen = <String>{};
      final deduped =
          list.where((e) => seen.add((e["name"] ?? "").toString())).toList();
      if (mounted) setState(() => _items = deduped);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _download(int index) async {
    final item = _items![index];
    final url = (item["url"] ?? "").toString();
    final name = (item["name"] ?? "app.apk").toString();
    if (url.isEmpty) return;
    setState(() {
      _downloading = index;
      _received = 0;
      _total = 0;
    });
    try {
      final dir = await getTemporaryDirectory();
      final file = File("${dir.path}/$name");
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      if (response.statusCode != 200) {
        throw StateError("下载失败 HTTP ${response.statusCode}");
      }
      _total = response.contentLength > 0 ? response.contentLength : 0;
      final sink = file.openWrite();
      await for (final chunk in response) {
        sink.add(chunk);
        _received += chunk.length;
        if (mounted) setState(() {});
      }
      await sink.close();
      client.close();
      if (!mounted) return;
      setState(() => _downloading = null);
      // 2026-11-24 统一安装卡片（rootNavigator 全屏弹层）。
      await showApkInstallDialog(context, file.path);
    } catch (e) {
      if (mounted) setState(() => _downloading = null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.downloadFailed('$e'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(AppLocalizations.of(context)!.systemApps, style: const TextStyle(fontSize: 20)),
        const Divider(),
        if (_downloading != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.downloadingProgress(
                    (_items![_downloading!]["appName"] ?? "").toString(),
                    formatBytes(_received),
                    _total > 0 ? " / ${formatBytes(_total)}" : "",
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: _total > 0 ? _received / _total : null,
                ),
              ],
            ),
          ),
          const Divider(),
        ],
        Expanded(
          child: _items == null && _error == null
              ? const Center(child: CircularProgressIndicator())
              : _error != null && _items == null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(AppLocalizations.of(context)!.loadFailed(_error ?? ''),
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.redAccent)),
                          const SizedBox(height: 16),
                          FilledButton(autofocus: true, onPressed: _load, child: Text(AppLocalizations.of(context)!.retry)),
                        ],
                      ),
                    )
                  : ListView(
                      children: [
                        for (var i = 0; i < _items!.length; i++)
                          FocusableSettingsTile(
                            autofocus: i == 0,
                            leading: _buildIcon(_items![i]),
                            title: Text(
                              (_items![i]["appName"] ?? _items![i]["name"] ?? "").toString(),
                              style: theme.textTheme.bodyMedium,
                            ),
                            trailing: _downloading == i
                                ? null
                                : Text(
                                    formatBytes((_items![i]["size"] as num?)?.toInt() ?? 0),
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: Colors.white54),
                                  ),
                            onPressed:
                                _downloading != null ? null : () => _download(i),
                          ),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget _buildIcon(dynamic item) {
    final iconUrl = (item["icon"] ?? "").toString();
    if (iconUrl.isEmpty) {
      return const Icon(Icons.android, size: 36);
    }
    return Image.network(
      iconUrl,
      width: 36,
      height: 36,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const Icon(Icons.android, size: 36),
    );
  }
}

// ============ 局域网推送：备份文件恢复确认页（2026-11-18） ============
// 推送页收到非 .apk 文件时跳到这里：确认后执行备份恢复（同备份管理页的恢复逻辑）。

class BackupRestoreConfirmPage extends StatefulWidget {
  static const String routeName = "backup_restore_confirm";

  final String path;

  const BackupRestoreConfirmPage({super.key, required this.path});

  @override
  State<BackupRestoreConfirmPage> createState() => _BackupRestoreConfirmPageState();
}

class _BackupRestoreConfirmPageState extends State<BackupRestoreConfirmPage> {
  bool _restoring = false;
  String? _error;

  String get _fileName => widget.path.split('/').last;

  Future<void> _restore() async {
    setState(() {
      _restoring = true;
      _error = null;
    });
    try {
      final backupService = context.read<BackupService>();
      final settingsService = context.read<SettingsService>();
      final appsService = context.read<AppsService>();
      await backupService.importBackup(File(widget.path), settingsService);
      settingsService.reload();
      await appsService.refreshState();
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _restoring = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(AppLocalizations.of(context)!.lanPush, style: const TextStyle(fontSize: 20)),
        const Divider(),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.settings_backup_restore, size: 56, color: Colors.white54),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context)!.restoreBackup, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    _fileName,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                Text(AppLocalizations.of(context)!.restoreOverwriteWarning,
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.white38)),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(AppLocalizations.of(context)!.restoreFailed(_error ?? ''),
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.redAccent)),
                ],
              ],
            ),
          ),
        ),
        const Divider(),
        if (_restoring)
          const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FocusableSettingsTile(
                leading: const Icon(Icons.cancel_outlined),
                title: Text(AppLocalizations.of(context)!.cancel, style: theme.textTheme.bodyMedium),
                onPressed: () => Navigator.of(context).pop(),
              ),
              FocusableSettingsTile(
                autofocus: true,
                leading: const Icon(Icons.settings_backup_restore, color: Colors.green),
                title: Text(AppLocalizations.of(context)!.restoreAction, style: theme.textTheme.bodyMedium),
                onPressed: _restore,
              ),
            ],
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
