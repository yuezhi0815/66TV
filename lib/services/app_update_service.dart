/*
 * 66TV 更新检查共享逻辑（2026-12-03 用户要求：合并开机 / 关于页两处重复实现）。
 *
 * 数据源：仓库内静态 version.json（gitee raw 下载，不经 API、无 token）。
 * 版本比对：versionCode（int）与本地 buildNumber 比，远端新才提示。
 *
 * 两个入口（flauncher 开机自检、tv66_about_dialog 手动检查）都调
 * AppUpdateService.check()，拿到结果后各按自己的 UI 方式呈现：
 *   - 开机：有更新则弹 AppUpdateDialog；
 *   - 关于页：有更新弹对话框，否则 SnackBar 提示「已是最新版本」。
 */

import 'package:flauncher/flauncher_channel.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// 更新检查结果。
class UpdateCheckResult {
  /// 远端是否有更新版本。
  final bool hasUpdate;

  /// 原始 release Map（含 versionName/versionCode/notes/url）。
  final Map<dynamic, dynamic> release;

  /// 本地版本信息（version / buildNumber）。
  final PackageInfo localInfo;

  const UpdateCheckResult({
    required this.hasUpdate,
    required this.release,
    required this.localInfo,
  });
}

/// 更新检查服务：取远端 release + 版本比对。无状态，直接静态方法调用。
class AppUpdateService {
  AppUpdateService._();

  /// 从 version.json 取最新版本并与本地比对。
  /// 返回 null 表示检查失败/无有效数据（网络失败、字段缺失等）。
  static Future<UpdateCheckResult?> check() async {
    try {
      final channel = FLauncherChannel();
      final release = await channel.fetchOwnLatestRelease();
      if (release == null) return null;
      final url = release['url']?.toString() ?? '';
      if (url.isEmpty) return null;

      final remoteCode = release['versionCode'] is int
          ? release['versionCode'] as int
          : int.tryParse(release['versionCode']?.toString() ?? '');
      if (remoteCode == null) return null;

      final info = await PackageInfo.fromPlatform();
      final localCode = int.tryParse(info.buildNumber);
      if (localCode == null) return null;

      return UpdateCheckResult(
        hasUpdate: remoteCode > localCode,
        release: release,
        localInfo: info,
      );
    } catch (_) {
      return null;
    }
  }
}
