import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/providers/backup_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flauncher/widgets/settings/backup_manager_page.dart';
import 'package:flauncher/widgets/install/install_panel.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flauncher/widgets/settings/wallpaper_source_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';

class BackupRestorePage extends StatefulWidget {
  static const String routeName = "backup_restore_panel";

  const BackupRestorePage({Key? key}) : super(key: key);

  @override
  State<BackupRestorePage> createState() => _BackupRestorePageState();
}

class _BackupRestorePageState extends State<BackupRestorePage>
    with WidgetsBindingObserver {
  // 2026-11-18 导出存储权限门：点了「去授权」跳系统设置页后，回来（resume）
  // 自动重试导出（同「安装」本机浏览的处理模式）。
  bool _pendingExportAfterResume = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _pendingExportAfterResume) {
      _pendingExportAfterResume = false;
      if (mounted) {
        final localizations = AppLocalizations.of(context)!;
        _export(context, localizations);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Column(
      children: [
        Text(localizations.backupAndRestore,
            style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // 2026-11-18 用户要求：「导出备份」改名「保存配置」；「共享备份」删除
                //（盒子生态无接收方，且备份管理页已有局域网推送下载）。
                FocusableSettingsTile(
                  autofocus: true,
                  leading: const Icon(Icons.upload_file),
                  title: Text(localizations.saveConfig,
                      style: Theme.of(context).textTheme.bodyMedium),
                  onPressed: () => _export(context, localizations),
                ),
                // 2026-11-18 「导入备份」改为「备份管理」：进入后逐条列出备份，
                // 每条提供 恢复/删除 两个按钮。
                FocusableSettingsTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(localizations.configBackupManager,
                      style: Theme.of(context).textTheme.bodyMedium),
                  onPressed: () => Navigator.of(context)
                      .pushNamed(BackupManagerPage.routeName),
                ),
                // 2026-11-18 用户要求：与「安装」的局域网推送同一入口；网页按后缀分流——
                // .apk 走安装流程，.json 备份走恢复流程。
                // 2026-11-19 改为设置面板内部页 pushNamed（原方案叠第二层独立
                // SidePanelDialog 在这类 GPU 上复现黑三角楔区；内部页单层面板干净）。
                FocusableSettingsTile(
                  leading: const Icon(Icons.upload_file),
                  title: Text(localizations.lanPush,
                      style: Theme.of(context).textTheme.bodyMedium),
                  trailing: Text(localizations.uploadApkOrBackup,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.white54)),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(PushPage.routeName),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 2026-11-18 导出权限门：以公共 Download 的实际写入探针为准（跨 API 层级都准确），
  // 不可写 = 缺存储授权，先引导用户授权（同「安装」本机浏览），而不是悄悄导到私有目录。
  Future<void> _export(
      BuildContext context, AppLocalizations localizations) async {
    final backupService = context.read<BackupService>();
    final publicDir = await backupService.getPublicBackupDirectory();
    if (publicDir == null) {
      if (context.mounted) {
        await _showStorageGateDialog(context, localizations);
      }
      return;
    }
    await _doExport(context, localizations, warnPrivateDir: false);
  }

  Future<void> _showStorageGateDialog(
      BuildContext context, AppLocalizations localizations) async {
    final action = await showDialog<String>(
      context: context,
      // 2026-11-23 用户要求：所有对话框采用统一标准模板（app_prompts.dart）。
      builder: (dialogContext) => AppConfirmDialog(
        title: localizations.storagePermissionRequired,
        body: Text(localizations.storagePermissionDesc),
        actions: [
          AppPillButton(
            label: localizations.cancel,
            onPressed: () => Navigator.of(dialogContext).pop('cancel'),
          ),
          AppPillButton(
            label: localizations.exportToPrivateDir,
            onPressed: () => Navigator.of(dialogContext).pop('private'),
          ),
          AppPillButton(
            label: localizations.grantAccess,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop('grant'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (action == 'grant') {
      // 返回 true = 运行时弹窗即时授权（API 23-29），立即重试；
      // 返回 false = 已跳系统设置页，授权完成靠 lifecycle resume 重试。
      final grantedNow = await FLauncherChannel().grantStorageAccess();
      if (!context.mounted) return;
      if (grantedNow) {
        _export(context, localizations);
      } else {
        _pendingExportAfterResume = true;
      }
    } else if (action == 'private') {
      await _doExport(context, localizations, warnPrivateDir: true);
    }
  }

  Future<void> _doExport(BuildContext context, AppLocalizations localizations,
      {required bool warnPrivateDir}) async {
    try {
      final settingsService = context.read<SettingsService>();
      final path =
          await context.read<BackupService>().exportBackup(settingsService);
      if (context.mounted) {
        // 2026-11-21 用户要求：导出结果用统一贴底提示条，不再弹居中对话框。
        ScaffoldMessenger.of(context).showSnackBar(imageSnackBar(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline,
                  color: Colors.lightGreenAccent),
              const SizedBox(width: 8),
              Flexible(
                child: Text(warnPrivateDir
                    ? localizations.privateDirWarning(path)
                    : localizations.exportSuccess(path)),
              ),
            ],
          ),
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(imageSnackBar(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                    '${localizations.exportFailed}: ${localizations.exportError(e.toString())}'),
              ),
            ],
          ),
        ));
      }
    }
  }
}
