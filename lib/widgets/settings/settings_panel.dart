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

import 'package:flauncher/widgets/side_panel_dialog.dart';
import 'package:flauncher/widgets/install/install_panel.dart';
import 'package:flauncher/widgets/settings/applications_panel_page.dart';
import 'package:flauncher/widgets/settings/launcher_sections_panel_page.dart';
import 'package:flauncher/widgets/settings/gradient_panel_page.dart';
import 'package:flauncher/widgets/settings/launcher_section_panel_page.dart';
import 'package:flauncher/widgets/settings/settings_panel_page.dart';
import 'package:flauncher/widgets/settings/status_bar_panel_page.dart';
import 'package:flauncher/widgets/settings/wallpaper_panel_page.dart';
import 'package:flauncher/widgets/settings/back_button_action_page.dart';
import 'package:flauncher/widgets/settings/date_time_format_page.dart';
import 'package:flauncher/widgets/settings/app_details_page.dart';
import 'package:flauncher/widgets/settings/accent_color_page.dart';
import 'package:flauncher/widgets/settings/misc_panel_page.dart';
import 'package:flauncher/widgets/settings/interface_settings_page.dart';
import 'package:flauncher/widgets/settings/screensaver_clock_style_page.dart';
import 'package:flauncher/widgets/settings/screensaver_animation_page.dart';
import 'package:flauncher/widgets/settings/themes_page.dart';
import 'package:flauncher/widgets/settings/theme_panel_page.dart';
import 'package:flauncher/widgets/settings/accessibility_page.dart';
import 'package:flauncher/widgets/settings/backup_manager_page.dart';
import 'package:flauncher/widgets/settings/backup_restore_page.dart';
import 'package:flauncher/widgets/settings/app_language_page.dart';
import 'package:flauncher/widgets/settings/blocked_notifications_page.dart';
import 'package:flauncher/widgets/settings/display_settings_page.dart';
import 'package:flauncher/widgets/settings/notifications_settings_page.dart';
import 'package:flauncher/widgets/settings/continue_watching_settings_page.dart';
import 'package:flauncher/widgets/settings/continue_watching_card_size_page.dart';
import 'package:flauncher/widgets/settings/continue_watching_max_items_page.dart';
import 'package:flauncher/widgets/settings/continue_watching_hide_threshold_page.dart';
import 'package:flauncher/widgets/settings/continue_watching_apps_page.dart';
import 'package:flauncher/models/app.dart';
import 'package:flutter/material.dart';

class SettingsPanel extends StatefulWidget {
  final String? initialRoute;

  const SettingsPanel({Key? key, this.initialRoute}) : super(key: key);

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel> {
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
        backgroundColor: Colors.black.withOpacity(0.35), // 2026-11-24 用户定稿 0.35（0.70→0.45→0.35）
        body: Stack(
          children: [
            // Tap outside to close
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(color: Colors.transparent),
            ),
            // The side panel
            // 2026-11-18 最终 340dp：能完整显示备份文件名即可（用户要求调窄）。
            SidePanelDialog(
              width: 340,
              isRightSide: false,
              child: Navigator(
                key: _navigatorKey,
                initialRoute: widget.initialRoute ?? SettingsPanelPage.routeName,
                onGenerateRoute: (settings) {
                  debugPrint("LTV-WP route: ${settings.name}");
                  switch (settings.name) {
                    case SettingsPanelPage.routeName:
                      return _FastPageRoute(builder: (_) => SettingsPanelPage());
                    case InterfaceSettingsPage.routeName:
                      return _FastPageRoute(builder: (_) => InterfaceSettingsPage());
                    case WallpaperPanelPage.routeName:
                      return _FastPageRoute(builder: (_) => WallpaperPanelPage());
                    case StatusBarPanelPage.routeName:
                      return _FastPageRoute(builder: (_) => StatusBarPanelPage());
                    case GradientPanelPage.routeName:
                      return _FastPageRoute(builder: (_) => GradientPanelPage());
                    case ApplicationsPanelPage.routeName:
                      return _FastPageRoute(builder: (_) => ApplicationsPanelPage());
                    case LauncherSectionsPanelPage.routeName:
                      return _FastPageRoute(builder: (_) => LauncherSectionsPanelPage());
                    case LauncherSectionPanelPage.routeName:
                      return _FastPageRoute(
                          builder: (_) => LauncherSectionPanelPage(sectionIndex: settings.arguments as int?));
                    case BackButtonActionPage.routeName:
                      return _FastPageRoute(builder: (_) => BackButtonActionPage());
                    case DateTimeFormatPage.routeName:
                      return _FastPageRoute(builder: (_) => DateTimeFormatPage());
                    case MiscPanelPage.routeName:
                      return _FastPageRoute(builder: (_) => MiscPanelPage());
                    case ScreensaverClockStylePage.routeName:
                      return _FastPageRoute(builder: (_) => const ScreensaverClockStylePage());
                    case ScreensaverAnimationPage.routeName:
                      return _FastPageRoute(builder: (_) => const ScreensaverAnimationPage());
                    case ThemePanelPage.routeName:
                      return _FastPageRoute(builder: (_) => const ThemePanelPage());
                    case ThemesPage.routeName:
                      return _FastPageRoute(builder: (_) => const ThemesPage());
                    case AccentColorPage.routeName:
                      return _FastPageRoute(builder: (_) => AccentColorPage());
                    case AccessibilityPage.routeName:
                      return _FastPageRoute(builder: (_) => const AccessibilityPage());
                    case BackupRestorePage.routeName:
                      return _FastPageRoute(builder: (_) => const BackupRestorePage());
                    case BackupManagerPage.routeName:
                      return _FastPageRoute(builder: (_) => const BackupManagerPage());
                    // 2026-11-19 局域网推送改为设置面板内部页（原方案叠第二层
                    // SidePanelDialog 盖在设置对话框上：这类 GPU 对同几何圆角路径
                    // 的 clip 三角化会切出黑三角楔区，像素级实测复现 270+/300+ 暗点；
                    // 内部单层面板无合成问题）。确认页同导航器内按路由打开。
                    case PushPage.routeName:
                      return _FastPageRoute(builder: (_) => const PushPage());
                    // 2026-11-24 InstallConfirmPage 已删：局域网推送收到 .apk 时
                    // PushPage 内直接 showApkInstallDialog（apk_install_card.dart）。
                    case BackupRestoreConfirmPage.routeName:
                      return _FastPageRoute(
                          builder: (_) => BackupRestoreConfirmPage(path: settings.arguments as String));
                    case AppLanguagePage.routeName:
                      return _FastPageRoute(builder: (_) => const AppLanguagePage());
                    case BlockedNotificationsPage.routeName:
                      return _FastPageRoute(builder: (_) => const BlockedNotificationsPage());
                    case DisplaySettingsPage.routeName:
                      return _FastPageRoute(builder: (_) => const DisplaySettingsPage());
                    case NotificationsSettingsPage.routeName:
                      return _FastPageRoute(builder: (_) => const NotificationsSettingsPage());
                    case ContinueWatchingSettingsPage.routeName:
                      return _FastPageRoute(builder: (_) => const ContinueWatchingSettingsPage());
                    case ContinueWatchingCardSizePage.routeName:
                      return _FastPageRoute(builder: (_) => const ContinueWatchingCardSizePage());
                    case ContinueWatchingMaxItemsPage.routeName:
                      return _FastPageRoute(builder: (_) => const ContinueWatchingMaxItemsPage());
                    case ContinueWatchingHideThresholdPage.routeName:
                      return _FastPageRoute(builder: (_) => const ContinueWatchingHideThresholdPage());
                    case ContinueWatchingAppsPage.routeName:
                      return _FastPageRoute(builder: (_) => const ContinueWatchingAppsPage());
                    case AppDetailsPage.routeName:
                      return _FastPageRoute(
                          builder: (_) => AppDetailsPage(application: settings.arguments as App));
                    default:
                      throw ArgumentError.value(settings.name, "settings.name", "Route not supported.");
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A snappy page route with zero transition delay for instant, glitch-free TV navigation.
class _FastPageRoute<T> extends PageRouteBuilder<T> {
  _FastPageRoute({required Widget Function(BuildContext) builder})
      : super(
          pageBuilder: (context, _, __) => builder(context),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        );
}
