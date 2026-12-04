import 'dart:async';

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/backup_service.dart';
import 'package:flauncher/providers/builtin_pools_service.dart';
import 'package:flauncher/providers/install_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flauncher/widgets/settings/wallpaper_source_widgets.dart';
import 'package:flauncher/widgets/install/install_panel.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// 2026-11-18 备份管理页（用户要求）：由「导入备份」入口改来。
// 逐条列出所有备份，每条两个按钮：恢复 / 删除。
class BackupManagerPage extends StatefulWidget {
  static const String routeName = "backup_manager_panel";

  const BackupManagerPage({Key? key}) : super(key: key);

  @override
  State<BackupManagerPage> createState() => _BackupManagerPageState();
}

class _BackupManagerPageState extends State<BackupManagerPage>
    with WidgetsBindingObserver {
  // 2026-11-18 权限门：公共 Download 探针失败 + 列表为空时，显示「去授权」引导；
  // 跳系统设置页授权后靠 lifecycle resume 自动重拉列表（同导出权限门模式）。
  bool _pendingReloadAfterResume = false;
  Future<List<BackupFileEntry>>? _listFuture;
  bool? _storageGranted; // null=检测中。2026-11-18 改判据：直接查权限而非写探针
  //（Mbox FUSE 写探针宽松能过，但无 MANAGE_EXTERNAL_STORAGE 时读目录返回空）。
  // 跨条目显式导航（方向键策略在本页失效，见 _BackupEntryTile 注释）用。
  final List<GlobalKey<_BackupEntryTileState>> _tileKeys = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reload();
    // 2026-11-18 手机下载备份：进入本页即确保局域网服务器（8686）在跑，
    // 头部显示 http://盒子IP:8686/backups 供手机浏览器取回备份。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InstallService>().startServer();
    });
    // 2026-11-18 权限检查独立于列表加载：警示条在 FutureBuilder 之外，
    // 必须 setState 重建 State.build 才会出现（此前在 Future 内赋值导致永不显示）。
    _refreshStorageAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _pendingReloadAfterResume) {
      _pendingReloadAfterResume = false;
      if (mounted) {
        setState(_reload);
        _refreshStorageAccess();
      }
    }
  }

  Future<void> _refreshStorageAccess() async {
    final granted = await FLauncherChannel().canReadExternalStorage();
    if (mounted) setState(() => _storageGranted = granted);
  }

  void _reload() {
    _listFuture = _loadWithAccessCheck();
  }

  Future<List<BackupFileEntry>> _loadWithAccessCheck() async {
    // 权限判定见 _refreshStorageAccess；这里只拉列表。
    return context.read<BackupService>().getBackupFiles();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(AppLocalizations.of(context)!.configBackupManager,
            style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        _buildDownloadHint(theme),
        const Divider(),
        // 2026-11-18 权限门（用户要求，同「安装应用」首页样式）：无 MANAGE_EXTERNAL_STORAGE
        // 且列表为空时顶部警示条常驻（写探针宽松不可靠，见 _loadWithAccessCheck 注释）。
        if (_storageGranted == false) _buildStorageWarningTile(theme),
        Expanded(
          child: FutureBuilder<List<BackupFileEntry>>(
            future: _listFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                      AppLocalizations.of(context)!
                          .loadBackupFailed('${snapshot.error}'),
                      style: const TextStyle(color: Colors.red)),
                );
              }
              final entries = snapshot.data ?? [];
              if (entries.isEmpty) {
                return Center(
                    child: Text(AppLocalizations.of(context)!.noBackupFiles));
              }
              // 2026-11-18 局部用默认 ReadingOrder 策略：全局 RowByRow 策略与
              // 「条目聚焦才挂出按钮」的动态节点组合时方向键会卡住，此处绕开。
              // 注：实测本页方向键遍历对「带可聚焦后代的 Focus」整体失效，
              // 最终采用 _BackupEntryTile 内的显式键导航（onKeyEvent）。
              while (_tileKeys.length < entries.length) {
                _tileKeys.add(GlobalKey<_BackupEntryTileState>());
              }
              return ListView.builder(
                cacheExtent: 1000,
                itemCount: entries.length,
                itemBuilder: (context, index) => _BackupEntryTile(
                  key: _tileKeys[index],
                  entry: entries[index],
                  // 警示条显示时焦点给警示条，避免双 autofocus。
                  autofocus: index == 0 && _storageGranted != false,
                  index: index,
                  headerNodeAt: (i) => (i >= 0 && i < _tileKeys.length)
                      ? _tileKeys[i].currentState?._headerNode
                      : null,
                  onRestore: () => _restore(entries[index]),
                  onExport: () => showDialog(
                    context: context,
                    builder: (_) => const InstallPanel(
                      initialRoute: PushPage.routeName,
                      showBorder: false,
                    ),
                  ),
                  onDelete: () => _delete(entries[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // 手机下载提示行：显示局域网下载地址（服务器随本页自动启动）。
  Widget _buildDownloadHint(ThemeData theme) {
    return AnimatedBuilder(
      animation: context.read<InstallService>(),
      builder: (context, _) {
        final service = context.read<InstallService>();
        String text;
        if (service.serverUrl != null) {
          text = AppLocalizations.of(context)!
              .phoneDownloadUrl(service.serverUrl ?? '');
        } else if (service.lastError != null) {
          text = AppLocalizations.of(context)!.phoneDownloadFailed;
        } else {
          text = AppLocalizations.of(context)!.phoneDownloadStarting;
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.phone_iphone, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Expanded(
                child: Text(text,
                    style:
                        theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        );
      },
    );
  }

  // 2026-11-18 新装 app 无存储权限：同「安装应用」首页警示条样式，
  // 跳系统设置页授权后靠 lifecycle resume 自动重拉列表。
  Widget _buildStorageWarningTile(ThemeData theme) {
    final localizations = AppLocalizations.of(context)!;
    return FocusableSettingsTile(
      autofocus: true,
      leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
      title: Text(AppLocalizations.of(context)!.storageAccessWarning,
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.orange)),
      trailing: Text(localizations.openSettingsAction,
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white54)),
      onPressed: _grantAndReload,
    );
  }

  Future<void> _grantAndReload() async {
    // 返回 true = 运行时弹窗即时授权（API 23-29），立即重载；
    // 返回 false = 已跳系统设置页，靠 lifecycle resume 重载。
    final grantedNow = await FLauncherChannel().grantStorageAccess();
    if (!mounted) return;
    if (grantedNow) {
      setState(_reload);
      _refreshStorageAccess();
    } else {
      _pendingReloadAfterResume = true;
    }
  }

  // ---------- 恢复 ----------

  Future<void> _restore(BackupFileEntry entry) async {
    final localizations = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      // 2026-11-23 用户要求：所有对话框采用统一标准模板（app_prompts.dart）。
      builder: (dialogContext) => AppConfirmDialog(
        title: AppLocalizations.of(context)!.restoreBackup,
        body: Text(AppLocalizations.of(context)!.confirmRestore(entry.name)),
        actions: [
          AppPillButton(
            label: localizations.cancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppPillButton(
            label: AppLocalizations.of(context)!.restoreAction,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final backupService = context.read<BackupService>();
      final settingsService = context.read<SettingsService>();
      final appsService = context.read<AppsService>();
      await backupService.importBackup(entry.file, settingsService);
      settingsService.reload();
      await appsService.refreshState();
      // 2026-11-18 恢复后重拉内置池缓存（备份不含 builtin 池缓存）。
      unawaited(context.read<BuiltinPoolsService>().sync());
      if (mounted) {
        // 2026-12-04 用户要求：与「更换壁纸」的「已更换」提示统一，
        // 用贴底全宽状态条（imageSnackBar），不用悬浮小气泡 AppToast。
        ScaffoldMessenger.of(context).showSnackBar(
          imageSnackBar(
            content: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline,
                    color: Colors.lightGreenAccent),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)!.restoreSuccessBody),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          // 2026-11-23 用户要求：所有对话框采用统一标准模板（app_prompts.dart）。
          builder: (dialogContext) => AppConfirmDialog(
            title: localizations.importFailed,
            body: Text(localizations.importError(e.toString())),
            actions: [
              AppPillButton(
                label: localizations.ok,
                primary: true,
                autofocus: true,
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
            ],
          ),
        );
      }
    }
  }

  // ---------- 删除 ----------

  Future<void> _delete(BackupFileEntry entry) async {
    final localizations = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      // 2026-11-23 用户要求：所有对话框采用统一标准模板（app_prompts.dart）。
      builder: (dialogContext) => AppConfirmDialog(
        title: AppLocalizations.of(context)!.deleteBackupTitle,
        body: Text(AppLocalizations.of(context)!.confirmDelete(entry.name)),
        actions: [
          AppPillButton(
            label: localizations.cancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppPillButton(
            label: localizations.deleteAction,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await context.read<BackupService>().deleteBackup(entry);
    if (!mounted) return;
    if (ok) {
      setState(_reload);
    } else {
      showDialog(
        context: context,
        // 2026-11-23 用户要求：所有对话框采用统一标准模板（app_prompts.dart）。
        builder: (dialogContext) => AppConfirmDialog(
          title: AppLocalizations.of(context)!.deleteFailed,
          body: Text(AppLocalizations.of(context)!.deleteFailedBody),
          actions: [
            AppPillButton(
              label: localizations.ok,
              primary: true,
              autofocus: true,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        ),
      );
    }
  }

  // ---------- 工具 ----------
}

// 2026-11-18 改版 v3.2（15:17 用户小改动，定稿）：
// 1) ↑↓ 浏览条目时保留整条 Tile 焦点边框（primary 2px）；→ 进入按钮后大边框消失，
//    只剩按钮自身焦点边框。实现：边框条件=_headerNode.hasPrimaryFocus，
//    按钮聚焦时 hasFocus 仍 true（按钮行不收起）但 hasPrimaryFocus=false（边框消失）。
// 2) 三个按钮 ←→ 循环聚焦：恢复 ←=删除、删除 →=恢复。
// 3) 面板 340dp（能完整显示文件名即可）；按钮自然宽度 spaceEvenly 平均分布。
// 操作逻辑：↑↓=条目间移动；→=恢复；按钮 ↑↓=上/下一条目。
// 按钮行条件挂载安全：按钮是 _headerNode 的 Focus 后代（13:58 版坑）。
class _BackupEntryTile extends StatefulWidget {
  final BackupFileEntry entry;
  final bool autofocus;
  final int index;
  final FocusNode? Function(int index)? headerNodeAt;
  final VoidCallback onRestore;
  final VoidCallback onExport;
  final VoidCallback onDelete;

  const _BackupEntryTile({
    Key? key,
    required this.entry,
    required this.autofocus,
    required this.index,
    required this.headerNodeAt,
    required this.onRestore,
    required this.onExport,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<_BackupEntryTile> createState() => _BackupEntryTileState();
}

class _BackupEntryTileState extends State<_BackupEntryTile> {
  bool _focused = false;
  final FocusNode _headerNode = FocusNode(debugLabel: 'backup-entry-header');
  final List<FocusNode> _btnNodes = [
    FocusNode(debugLabel: 'backup-btn-restore'),
    FocusNode(debugLabel: 'backup-btn-export'),
    FocusNode(debugLabel: 'backup-btn-delete'),
  ];

  @override
  void initState() {
    super.initState();
    // 大边框条件=hasPrimaryFocus：按钮聚焦时其翻转需触发重建（onFocusChange 只在
    // 条目整体失焦/聚焦时触发，不覆盖「后代聚焦→primary 转移」）。
    _headerNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _headerNode.dispose();
    for (final n in _btnNodes) {
      n.dispose();
    }
    super.dispose();
  }

  bool _isKey(FocusNode node, KeyEvent event, LogicalKeyboardKey key) =>
      event is KeyDownEvent && event.logicalKey == key;

  void _focusPrevHeader() =>
      widget.headerNodeAt?.call(widget.index - 1)?.requestFocus();
  void _focusNextHeader() =>
      widget.headerNodeAt?.call(widget.index + 1)?.requestFocus();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entry = widget.entry;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 10),
      child: Focus(
        focusNode: _headerNode,
        autofocus: widget.autofocus,
        onFocusChange: (hasFocus) {
          setState(() => _focused = hasFocus);
          if (hasFocus) {
            Scrollable.ensureVisible(context,
                alignment: 0.5, duration: const Duration(milliseconds: 100));
          }
        },
        onKeyEvent: (node, event) {
          if (_isKey(node, event, LogicalKeyboardKey.arrowRight)) {
            _btnNodes[0].requestFocus();
            return KeyEventResult.handled;
          }
          if (_isKey(node, event, LogicalKeyboardKey.arrowDown)) {
            _focusNextHeader();
            return KeyEventResult.handled;
          }
          if (_isKey(node, event, LogicalKeyboardKey.arrowUp)) {
            _focusPrevHeader();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color:
                _focused ? Colors.white.withOpacity(0.07) : Colors.transparent,
            border: _headerNode.hasPrimaryFocus
                ? Border.all(color: theme.colorScheme.primary, width: 2)
                : Border.all(color: Colors.white12, width: 1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 信息行：图标 + 文件名 + 日期/大小（+ 聚焦时的位置行）。
              Row(
                children: [
                  const Icon(Icons.settings_backup_restore,
                      size: 16, color: Colors.white70),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.name,
                            style: theme.textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(
                          '${_formatDate(entry.lastModified)} (${_formatSize(entry.size)})',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                        // 第三行（仅聚焦显示）：位置。
                        if (_focused) ...[
                          const SizedBox(height: 2),
                          Text(
                            _displayLocation(entry.file.parent.path),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: Colors.grey),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              // 按钮行（仅聚焦显示）：恢复/导出/删除自然宽度、spaceEvenly 平均分布。
              if (_focused) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    FocusableActionButton(
                      focusNode: _btnNodes[0],
                      compact: true,
                      icon: Icons.restore,
                      label: AppLocalizations.of(context)!.restoreAction,
                      onPressed: widget.onRestore,
                      onKeyEvent: (node, event) {
                        if (_isKey(node, event, LogicalKeyboardKey.arrowLeft)) {
                          _btnNodes[2].requestFocus(); // 循环：恢复 ←=删除
                          return KeyEventResult.handled;
                        }
                        if (_isKey(
                            node, event, LogicalKeyboardKey.arrowRight)) {
                          _btnNodes[1].requestFocus();
                          return KeyEventResult.handled;
                        }
                        if (_isKey(node, event, LogicalKeyboardKey.arrowUp)) {
                          _focusPrevHeader();
                          return KeyEventResult.handled;
                        }
                        if (_isKey(node, event, LogicalKeyboardKey.arrowDown)) {
                          _focusNextHeader();
                          return KeyEventResult.handled;
                        }
                        return KeyEventResult.ignored;
                      },
                    ),
                    // 「导出」= 打开局域网推送页（手机浏览器按地址下载该备份）。
                    FocusableActionButton(
                      focusNode: _btnNodes[1],
                      compact: true,
                      icon: Icons.ios_share,
                      label: AppLocalizations.of(context)!.exportAction,
                      onPressed: widget.onExport,
                      onKeyEvent: (node, event) {
                        if (_isKey(node, event, LogicalKeyboardKey.arrowLeft)) {
                          _btnNodes[0].requestFocus();
                          return KeyEventResult.handled;
                        }
                        if (_isKey(
                            node, event, LogicalKeyboardKey.arrowRight)) {
                          _btnNodes[2].requestFocus();
                          return KeyEventResult.handled;
                        }
                        if (_isKey(node, event, LogicalKeyboardKey.arrowUp)) {
                          _focusPrevHeader();
                          return KeyEventResult.handled;
                        }
                        if (_isKey(node, event, LogicalKeyboardKey.arrowDown)) {
                          _focusNextHeader();
                          return KeyEventResult.handled;
                        }
                        return KeyEventResult.ignored;
                      },
                    ),
                    FocusableActionButton(
                      focusNode: _btnNodes[2],
                      compact: true,
                      icon: Icons.delete_outline,
                      label: AppLocalizations.of(context)!.deleteAction,
                      labelColor: Colors.redAccent,
                      onPressed: widget.onDelete,
                      onKeyEvent: (node, event) {
                        if (_isKey(node, event, LogicalKeyboardKey.arrowLeft)) {
                          _btnNodes[1].requestFocus();
                          return KeyEventResult.handled;
                        }
                        if (_isKey(
                            node, event, LogicalKeyboardKey.arrowRight)) {
                          _btnNodes[0].requestFocus(); // 循环：删除 →=恢复
                          return KeyEventResult.handled;
                        }
                        if (_isKey(node, event, LogicalKeyboardKey.arrowUp)) {
                          _focusPrevHeader();
                          return KeyEventResult.handled;
                        }
                        if (_isKey(node, event, LogicalKeyboardKey.arrowDown)) {
                          _focusNextHeader();
                          return KeyEventResult.handled;
                        }
                        return KeyEventResult.ignored;
                      },
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDate(DateTime dateTime) {
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} "
        "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  String _displayLocation(String dirPath) {
    const internal = '/storage/emulated/0';
    if (dirPath == internal)
      return AppLocalizations.of(context)!.internalStorage;
    if (dirPath.startsWith('$internal/'))
      return '${AppLocalizations.of(context)!.internalStorage}/${dirPath.substring(internal.length + 1)}';
    return dirPath;
  }
}

// 备份管理页内的小型可聚焦按钮（图标+文字，焦点框高亮）。
class FocusableActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool autofocus;
  final Color? labelColor;
  final FocusNode? focusNode;
  final KeyEventResult Function(FocusNode node, KeyEvent event)? onKeyEvent;
  final bool skipTraversal;
  // 竖排紧凑模式（备份管理右侧按钮列）：更小的内边距与字号，宽度受父约束。
  final bool compact;

  const FocusableActionButton({
    Key? key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.autofocus = false,
    this.labelColor,
    this.focusNode,
    this.onKeyEvent,
    this.skipTraversal = false,
    this.compact = false,
  }) : super(key: key);

  @override
  State<FocusableActionButton> createState() => _FocusableActionButtonState();
}

class _FocusableActionButtonState extends State<FocusableActionButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.labelColor ?? Theme.of(context).colorScheme.primary;
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent:
            CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed()),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) => widget.onPressed()),
      },
      child: Focus(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onKeyEvent: widget.onKeyEvent,
        skipTraversal: widget.skipTraversal,
        onFocusChange: (hasFocus) {
          setState(() => _focused = hasFocus);
          if (hasFocus) {
            Scrollable.ensureVisible(context,
                alignment: 0.5, duration: const Duration(milliseconds: 100));
          }
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: widget.compact
                ? const EdgeInsets.symmetric(horizontal: 8, vertical: 5)
                : const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _focused
                  ? Colors.white.withOpacity(0.05)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: _focused
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary, width: 2)
                  : Border.all(color: Colors.white24, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: widget.compact ? 13 : 16, color: color),
                const SizedBox(width: 4),
                Text(widget.label,
                    style: TextStyle(
                        fontSize: widget.compact ? 12 : 13, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
