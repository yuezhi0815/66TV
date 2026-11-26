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

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/notifications_service.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'focusable_settings_tile.dart';
import 'blocked_notifications_page.dart';

class NotificationsSettingsPage extends StatefulWidget {
  static const String routeName = "notifications_settings_panel";

  const NotificationsSettingsPage({super.key});

  @override
  State<NotificationsSettingsPage> createState() =>
      _NotificationsSettingsPageState();
}

class _NotificationsSettingsPageState extends State<NotificationsSettingsPage>
    with WidgetsBindingObserver {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 2026-11-19 db 盒子实测：系统解绑通知监听服务的事件链有几秒延迟，
    // 用户切回页面时模型尚未更新；且部分 TV ROM 上 resumed 回调不可靠。
    // 页面打开期间定时重查两项权限，兜底任何外部变更（含悬浮窗权限）。
    _refreshTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (!mounted) return;
      final service = context.read<NotificationsService>();
      await service.checkPermission();
      await service.checkOverlayPermission();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final service = context.read<NotificationsService>();
        service.checkPermission();
        service.checkOverlayPermission();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final service = context.read<NotificationsService>();
      service.checkPermission();
      service.checkOverlayPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Column(
      children: [
        Text(localizations.notifications,
            style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            child: Consumer<NotificationsService>(
              builder: (context, service, _) {
                return Column(
                  children: [
                    FocusableSettingsTile(
                      autofocus: true,
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: Text(localizations.notificationAccess,
                          style: Theme.of(context).textTheme.bodyMedium),
                      trailing: Text(
                        service.hasPermission
                            ? localizations.granted
                            : localizations.permissionRequired,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: service.hasPermission
                                  ? Colors.green
                                  : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      onPressed: () async {
                        // 2026-11-20 用户要求：已授予状态下确定键也可跳转系统设置页，
                        // 便于手动关闭权限。跳转行为与状态无关。
                        final success = await service.requestPermission();
                        if (!success && context.mounted) {
                          _showNotificationPermissionGuide(context);
                        }
                      },
                    ),
                    if (service.hasPermission) ...[
                      FocusableSettingsTile(
                        leading:
                            const Icon(Icons.notifications_paused_outlined),
                        title: Text(localizations.hidePersistentNotifications,
                            style: Theme.of(context).textTheme.bodyMedium),
                        trailing: Text(
                          service.hidePersistentNotifications
                              ? localizations.enabled
                              : localizations.disabled,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: service.hidePersistentNotifications
                                        ? Colors.green
                                        : Colors.grey,
                                  ),
                        ),
                        onPressed: () => service.setHidePersistentNotifications(
                            !service.hidePersistentNotifications),
                      ),
                      FocusableSettingsTile(
                        leading: const Icon(Icons.block),
                        title: Text(localizations.blockedNotificationApps,
                            style: Theme.of(context).textTheme.bodyMedium),
                        trailing: Text(
                          service.blockedPackages.isEmpty
                              ? '0'
                              : '${service.blockedPackages.length}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: service.blockedPackages.isNotEmpty
                                        ? Colors.orange
                                        : Colors.grey,
                                  ),
                        ),
                        onPressed: () => Navigator.of(context)
                            .pushNamed(BlockedNotificationsPage.routeName),
                      ),
                      FocusableSettingsTile(
                        leading:
                            const Icon(Icons.picture_in_picture_alt_outlined),
                        title: Text(localizations.systemWidePopupAlert,
                            style: Theme.of(context).textTheme.bodyMedium),
                        trailing: Text(
                          !service.hasOverlayPermission
                              ? localizations.overlayPermissionRequired
                              : (service.systemPopupEnabled
                                  ? localizations.enabled
                                  : localizations.disabled),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: !service.hasOverlayPermission
                                        ? Colors.orange
                                        : (service.systemPopupEnabled
                                            ? Colors.green
                                            : Colors.grey),
                                  ),
                        ),
                        onPressed: () async {
                          await service.checkOverlayPermission();
                          if (!service.hasOverlayPermission) {
                            final success =
                                await service.requestOverlayPermission();
                            if (!success && context.mounted) {
                              _showOverlayPermissionGuide(context);
                            }
                          } else {
                            await service.setSystemPopupEnabled(
                                !service.systemPopupEnabled);
                          }
                        },
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showNotificationPermissionGuide(BuildContext context) async {
    final packageInfo = await PackageInfo.fromPlatform();
    final packageName = packageInfo.packageName;
    if (!context.mounted) return;

    showDialog(
      context: context,
      // 2026-11-23 用户要求：所有对话框采用统一标准模板（app_prompts.dart）。
      builder: (dialogContext) => AppConfirmDialog(
        title: AppLocalizations.of(context)!.notificationAccessAdb,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.notificationAccessInstructions,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(4),
              ),
              child: SelectableText(
                'adb shell cmd notification allow_listener $packageName/$packageName.LauncherNotificationListenerService',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          AppPillButton(
            label: AppLocalizations.of(context)!.openAppInfo,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context
                  .read<NotificationsService>()
                  .openAppNotificationSettings();
            },
          ),
          AppPillButton(
            label: AppLocalizations.of(context)!.ok,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _showOverlayPermissionGuide(BuildContext context) async {
    final packageInfo = await PackageInfo.fromPlatform();
    final packageName = packageInfo.packageName;
    if (!context.mounted) return;

    showDialog(
      context: context,
      // 2026-11-23 用户要求：所有对话框采用统一标准模板（app_prompts.dart）。
      builder: (context) => AppConfirmDialog(
        title: AppLocalizations.of(context)!.overlayPermission,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.overlayPermissionInstructions,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(4),
              ),
              child: SelectableText(
                'adb shell appops set $packageName SYSTEM_ALERT_WINDOW allow',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          AppPillButton(
            label: AppLocalizations.of(context)!.ok,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
