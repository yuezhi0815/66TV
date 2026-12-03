import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get aboutFlauncher => '关于 LTvLauncher';

  @override
  String get addCategory => '添加类别';

  @override
  String get addSection => '添加分区';

  @override
  String get alphabetical => '按字母顺序';

  @override
  String get appCardHighlightAnimation => '应用卡片高亮动画';

  @override
  String get appInfo => '应用信息';

  @override
  String get appKeyClick => '按键提示音';

  @override
  String get applications => '应用';

  @override
  String get autoHideAppBar => '自动隐藏状态栏';

  @override
  String get hotRecommendations => '热播推荐';

  @override
  String get liveButton => '直播按钮';

  @override
  String get shelltvNeedInstall => '播放功能需要安装ShellTV（v2.1 版本及以上），是否下载安装？';

  @override
  String get shelltvVersionLow => 'ShellTV 版本过旧，请升级后使用';

  @override
  String get shelltvVersionLowMessage => '当前 ShellTV 版本低于 2.0，播放功能无法正常使用，是否下载安装最新版？';

  @override
  String get shelltvFetchingUrl => '正在获取下载地址…';

  @override
  String get shelltvInstalling => '正在安装 ShellTV…';

  @override
  String get shelltvDownloading => '正在下载 ShellTV…';

  @override
  String get shelltvUrlFailed => '获取下载地址失败，请检查网络后重试';

  @override
  String get shelltvInstallFailed => '安装失败，请稍后重试';

  @override
  String get shelltvInstallDowngradeFailed => '已安装更高版本的 ShellTV，无需重装';

  @override
  String get shelltvDisabled => 'ShellTV 已停用';

  @override
  String get shelltvDisabledMessage => '检测到 ShellTV 处于停用状态，请到应用设置中启用后再观看。';

  @override
  String get shelltvNeedInstallPermission => '未开启「安装未知应用」权限，无法安装 ShellTV。请去开启，授权后自动继续下载。';

  @override
  String get shelltvWaitingPermission => '等待授权…';

  @override
  String get backButtonAction => '返回键行为';

  @override
  String get category => '类别';

  @override
  String get categories => '类别';

  @override
  String get columnCount => '列数';

  @override
  String get date => '日期';

  @override
  String get dateAndTimeFormat => '日期和时间格式';

  @override
  String get delete => '删除';

  @override
  String get dialogOptionBackButtonActionDoNothing => '无操作';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => '显示屏保';

  @override
  String get dialogOptionBackButtonActionShowClock => '显示时钟';

  @override
  String get dialogTextNoFileExplorer => '请安装文件管理器以选择图片。';

  @override
  String get dialogTitleBackButtonAction => '选择返回键行为';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title（类别）';
  }

  @override
  String formattedDate(String dateString) {
    return '格式化日期：$dateString';
  }

  @override
  String formattedTime(String timeString) {
    return '格式化时间：$timeString';
  }

  @override
  String get gradient => '渐变';

  @override
  String get favoriteApps => '收藏应用';

  @override
  String get grid => '网格';

  @override
  String get height => '高度';

  @override
  String get hide => '隐藏';

  @override
  String get hiddenApplications => '已隐藏应用';

  @override
  String get launcherSections => '分区';

  @override
  String get layout => '布局';

  @override
  String get loading => '加载中';

  @override
  String get manual => '手动';

  @override
  String get modifySection => '修改分区';

  @override
  String get mustNotBeEmpty => '不能为空';

  @override
  String get name => '名称';

  @override
  String get newSection => '新建分区';

  @override
  String get noDateFormatSpecified => '未指定日期格式';

  @override
  String get noTimeFormatSpecified => '未指定时间格式';

  @override
  String get nonTvApplications => '非电视应用';

  @override
  String get open => '打开';

  @override
  String get orSelectFormatSpecifiers => '或选择格式说明符';

  @override
  String get picture => '图片';

  @override
  String removeFrom(String name) {
    return '从$name中移除';
  }

  @override
  String get renameCategory => '重命名类别';

  @override
  String get reorder => '重新排序';

  @override
  String get row => '行';

  @override
  String get rowHeight => '行高';

  @override
  String get save => '保存';

  @override
  String get spacer => '间隔';

  @override
  String get spacerMaxHeightRequirement => '必须大于 0 且小于等于 500';

  @override
  String get statusBar => '首页';

  @override
  String get live => '直播';

  @override
  String get settings => '设置';

  @override
  String get show => '显示';

  @override
  String get showCategoryTitles => '显示类别标题';

  @override
  String get showCategoryAppCount => '在类别中显示应用数量';

  @override
  String get themes => '主题';

  @override
  String get hideHighlightOutlineOnHomescreen => '在主屏幕隐藏高亮边框';

  @override
  String get appSelectorTransitionAnimation => '应用选择器转场动画';

  @override
  String get sort => '排序';

  @override
  String get systemSettings => '更多设置';

  @override
  String get developerOptions => '开发者选项';

  @override
  String textAboutDialog(String repoUrl) {
    return 'LTvLauncher 是一款基于 FLauncher 定制的开源 Android TV 桌面启动器。\n\n由 LeanBitLab 开发。\n源代码可在 $repoUrl 获取。';
  }

  @override
  String get textEmptyCategory => '收藏为空，点击添加';

  @override
  String get time => '时间';

  @override
  String get titleStatusBarSettingsPage => '选择状态栏中显示的内容';

  @override
  String get tvApplications => '电视应用';

  @override
  String get type => '类型';

  @override
  String get typeInTheDateFormat => '输入日期格式';

  @override
  String get typeInTheHourFormat => '输入时间格式';

  @override
  String get uninstall => '卸载';

  @override
  String get wallpaper => '壁纸';

  @override
  String get wallpaperBlur => '模糊处理';

  @override
  String get wallpaperBlurOff => '不处理';

  @override
  String get withEllipsisAddTo => '添加到…';

  @override
  String get timeBasedWallpaper => '按时间切换壁纸';

  @override
  String get pickDayWallpaper => '选择日间壁纸';

  @override
  String get pickNightWallpaper => '选择夜间壁纸';

  @override
  String get accessibility => '无障碍';

  @override
  String get defaultLauncherIsDefault => '66TV 是默认桌面';

  @override
  String get defaultLauncherNotDefault => '66TV 不是默认桌面';

  @override
  String get setAsDefaultLauncher => '设为默认桌面';

  @override
  String get defaultLauncherDescription => '设为默认桌面后，按 Home 键将始终返回 66TV。电视开机也会直接进入 66TV。';

  @override
  String get inputs => '输入源';

  @override
  String get inputSources => '输入源';

  @override
  String get backupAndRestore => '备份与恢复';

  @override
  String get exportBackup => '导出备份';

  @override
  String get importBackup => '导入备份';

  @override
  String exportSuccess(String path) {
    return '备份已成功导出到 $path';
  }

  @override
  String get importSuccess => '备份导入成功';

  @override
  String get importConfirm => '确定要导入备份吗？这将会覆盖你当前的设置和布局。';

  @override
  String importError(String error) {
    return '导入备份失败：$error';
  }

  @override
  String exportError(String error) {
    return '导出备份失败：$error';
  }

  @override
  String get shareBackup => '共享备份';

  @override
  String get shareBackupDescription => '与局域网中的其他设备共享备份';

  @override
  String get stopSharing => '停止共享';

  @override
  String get localNetworkSharingActive => '局域网共享已开启！';

  @override
  String get localNetworkSharingInstructions => '将另一台设备连接到同一 Wi-Fi 网络，并在浏览器中打开以下地址：';

  @override
  String get localNetworkSharingDetails => '你可以在此下载电视的设置/布局，或将备份文件上传回这台电视。';

  @override
  String failedToStartServer(String error) {
    return '启动共享服务失败：$error';
  }

  @override
  String get notificationBell => '通知铃铛';

  @override
  String get autoHideNotificationBell => '自动隐藏通知铃铛';

  @override
  String get continueWatching => '继续观看';

  @override
  String get showContinueWatchingOnHome => '在主页显示「继续观看」';

  @override
  String get permissionDeniedContinueWatching => '显示「继续观看」需要权限';

  @override
  String get interface => '界面';

  @override
  String get system => '系统';

  @override
  String get accentColor => '强调色';

  @override
  String get miscellaneous => '其他';

  @override
  String get brightnessScheduler => '亮度定时';

  @override
  String get screensaverSettings => '屏保设置';

  @override
  String get screensaverClockStyle => '屏保时钟样式';

  @override
  String get screensaverAnimation => '屏幕保护动画';

  @override
  String get screensaverAnimationBounce => 'DVD 弹跳';

  @override
  String get screensaverAnimationBounceSubtitle => '经典 DVD 图标边缘碰撞变色弹跳';

  @override
  String get screensaverAnimationFade => '极简淡入淡出';

  @override
  String get screensaverAnimationFadeSubtitle => '在不同位置平滑淡出与淡入';

  @override
  String get screensaverAnimationScatter => '字符散开';

  @override
  String get screensaverAnimationScatterSubtitle => '趣味跳跃字符';

  @override
  String get dataUsagePeriod => '数据使用周期';

  @override
  String get notificationAccess => '通知访问权限';

  @override
  String get notificationAccessPrompt => '通知访问权限需要在系统设置中开启，是否前往？';

  @override
  String get granted => '已授予';

  @override
  String get permissionRequired => '需要权限';

  @override
  String get systemWidePopupAlert => '全局弹窗提醒';

  @override
  String get overlayPermissionRequired => '需要悬浮窗权限';

  @override
  String get enabled => '已启用';

  @override
  String get notEnabled => '未启用';

  @override
  String get disabled => '已禁用';

  @override
  String get showAppNamesBelowIcons => '在图标下方显示应用名称';

  @override
  String get dataUsage => '数据使用';

  @override
  String get networkIndicator => '网络';

  @override
  String get homeButtonFix => 'Home 键修复（Google TV）';

  @override
  String get startOnBoot => '开机时启动 (Google TV / Fire TV)';

  @override
  String get appLanguage => '语言';

  @override
  String get systemDefault => '跟随系统';

  @override
  String get english => '英语';

  @override
  String get spanish => '西班牙语';

  @override
  String get ukrainian => '乌克兰语';

  @override
  String get chinese => '中文';

  @override
  String get french => '法语';

  @override
  String get german => '德语';

  @override
  String get japanese => '日语';

  @override
  String get portuguese => '葡萄牙语';

  @override
  String get russian => '俄语';

  @override
  String get italian => '意大利语';

  @override
  String get hindi => '印地语';

  @override
  String get korean => '韩语';

  @override
  String get arabic => '阿拉伯语';

  @override
  String get turkish => '土耳其语';

  @override
  String get slovenian => '斯洛文尼亚语';

  @override
  String get hebrew => '希伯来语';

  @override
  String get hidePersistentNotifications => '隐藏常驻通知';

  @override
  String get hidePersistentNotificationsDesc => '隐藏后台服务和系统常驻通知';

  @override
  String get blockedNotificationApps => '已屏蔽的应用';

  @override
  String get blockAppNotifications => '屏蔽通知';

  @override
  String get unblockAppNotifications => '取消屏蔽通知';

  @override
  String get noBlockedApps => '暂无已屏蔽的应用';

  @override
  String get persistentNotification => '常驻';

  @override
  String get unblockAll => '全部取消屏蔽';

  @override
  String get weather => '天气';

  @override
  String get showWeatherWarnings => '显示降雨及天气预警';

  @override
  String get temperatureUnit => '温度单位';

  @override
  String get celsius => '摄氏度 (°C)';

  @override
  String get fahrenheit => '华氏度 (°F)';

  @override
  String get breezyWeatherSetupHint => '安装 Breezy Weather 并在其设置中开启“本地数据共享”/“Gadgetbridge”以显示天气和降雨预警。';

  @override
  String get displayAndScreensaver => '屏幕保护';

  @override
  String get notifications => '通知';

  @override
  String get continueWatchingDescription => '在主屏幕上显示支持的应用最近观看的电影和电视剧';

  @override
  String get continueWatchingPermissionDesc => '需要特殊权限才能读取电视应用的观看历史记录：';

  @override
  String get requestPermission => '请求权限';

  @override
  String get dismiss => '关闭';

  @override
  String get openApp => '打开';

  @override
  String get notificationOptions => '通知选项';

  @override
  String get noBlockedAppsDesc => '当前所有应用均允许显示通知';

  @override
  String get notificationsAllowed => '允许通知';

  @override
  String get notificationsBlocked => '已屏蔽通知';

  @override
  String get dpadDismissHint => '左键: 关闭 • 确定: 选项';

  @override
  String get autoAddNewApps => '将新安装的应用添加到启动器';

  @override
  String get ok => '确定';

  @override
  String get cancel => '取消';

  @override
  String get accessibilityPermission => '无障碍权限';

  @override
  String get addToCategory => '添加到分类';

  @override
  String get allHiddenProgramsRestored => '已恢复所有隐藏的节目';

  @override
  String get appsWithContinueWatching => '支持继续观看的应用';

  @override
  String get cardSize => '卡片大小';

  @override
  String get clearCustomBanner => '清除自定义横幅';

  @override
  String get customName => '自定义名称';

  @override
  String get customNameEllipsis => '自定义…';

  @override
  String get selectName => '选择名称';

  @override
  String get sectionFavorites => '收藏夹';

  @override
  String get sectionMoviesShows => '影视';

  @override
  String get sectionMusic => '音乐';

  @override
  String get sectionGames => '游戏';

  @override
  String get sectionEntertainment => '娱乐';

  @override
  String get sectionLiveTv => '直播';

  @override
  String get sectionSports => '体育';

  @override
  String get sectionNews => '新闻';

  @override
  String get sectionTools => '工具';

  @override
  String get episodeVideoDetails => '剧集与视频详情';

  @override
  String failedToClearBanner(String error) {
    return '清除自定义横幅失败：$error';
  }

  @override
  String failedToSetBanner(String error) {
    return '设置自定义横幅失败：$error';
  }

  @override
  String get hideNearlyFinished => '隐藏快看完的条目';

  @override
  String get lastUsed => '最近使用';

  @override
  String get maximumItems => '最大条目数';

  @override
  String get notificationAccessAdb => '通知读取权限（需 ADB 授予）';

  @override
  String get openAppInfo => '打开应用信息';

  @override
  String get overlayPermission => '悬浮窗权限';

  @override
  String get playResume => '播放 / 继续';

  @override
  String get playbackPercentage => '播放百分比';

  @override
  String get playbackProgressBar => '播放进度条';

  @override
  String get setCustomBanner => '设置自定义横幅';

  @override
  String get watchNextAccessAdb => 'Watch Next 权限（需 ADB 授予）';

  @override
  String get clearAll => '全部清除';

  @override
  String get exportFailed => '导出失败';

  @override
  String get exportSuccessTitle => '导出成功';

  @override
  String get importLabel => '导入';

  @override
  String get importFailed => '导入失败';

  @override
  String get importSuccessTitle => '导入成功';

  @override
  String get shareFailed => '分享失败';

  @override
  String get noBackupFilesFound => '未找到备份文件';

  @override
  String failedToShareBackup(String error) {
    return '分享备份失败：$error';
  }

  @override
  String get supportAndDonate => '支持与捐赠';

  @override
  String get addToFavorites => '加入收藏';

  @override
  String get removeFromFavorites => '取消收藏';

  @override
  String get autoUpdateWallpaper => '自动更新';

  @override
  String get wallpaperUpdateInterval => '更新频率';

  @override
  String get intervalMinute => '1 分钟';

  @override
  String get intervalNever => '不更新';

  @override
  String intervalMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String get reorderSectionsHint => '按 ◄ / ► 选中后，用 ▲ / ▼ 调整顺序。分隔线以上的分区固定置顶，不可移动；下方的分区不可越过分隔线';

  @override
  String get notificationAccessInstructions => 'Android TV 没有提供“通知访问”的系统设置界面（用于监听其他应用的通知）。\n\n注意：在电视应用设置中开启“显示通知”仅控制本应用发出的通知，与通知访问无关。\n\n如需授予通知访问权限，请通过 ADB 连接电视并执行：';

  @override
  String get overlayPermissionInstructions => '在此设备上无法自动打开悬浮窗权限设置界面。\n\n如需启用悬浮弹窗，请在连接到电视的电脑上通过 ADB 手动授予权限：';

  @override
  String get wallpaperSource => '数据源';

  @override
  String get wallpaperSourceUrl => '网址';

  @override
  String get wallpaperSourceFolder => '本地文件夹';

  @override
  String get wallpaperUrl => '壁纸 URL';

  @override
  String get wallpaperFolderPath => '文件夹路径';

  @override
  String wallpaperFolderImages(int count) {
    return '$count 张图片';
  }

  @override
  String get wallpaperFolderInvalid => '文件夹不存在或没有图片';

  @override
  String get browseFolders => '浏览文件夹';

  @override
  String get selectThisFolder => '使用此文件夹';

  @override
  String get parentFolder => '上级目录';

  @override
  String get wallpaperChannelHome => '壁纸（首页）';

  @override
  String get wallpaperChannelApps => '背景（应用页）';

  @override
  String get wallpaperChannelScreensaver => '屏保';

  @override
  String get wallpaperSourceBuiltin => '系统自带';

  @override
  String get wallpaperSourceNone => '无（仅色调）';

  @override
  String get manualSelectImage => '手动选择图片';

  @override
  String get nextImage => '换一张';

  @override
  String get autoUpdateBackground => '自动切换背景';

  @override
  String get backgroundUpdateInterval => '切换频度';

  @override
  String get screensaverUpdateInterval => '图片切换频度';

  @override
  String get imageUpdateFailed => '未获取到图片（请检查来源）';

  @override
  String get imageApplied => '图片已更新';

  @override
  String get screensaverNote => '屏保图片始终自动轮换。';

  @override
  String get wallpaperUrlEditingHint => '按 OK 编辑，按返回键完成';

  @override
  String get wallpaperUrlHint => 'http://... 或 https://...';

  @override
  String get wallpaperHomeSection => '主页设置';

  @override
  String get wallpaperAppsSection => '应用页设置';

  @override
  String get installTitle => '安装应用';

  @override
  String get installStorageAccessRequired => '浏览文件需要存储访问权限';

  @override
  String get installGrantAccess => '去授权';

  @override
  String get installLocal => '本机安装';

  @override
  String get installLocalDesc => '浏览 U 盘或本机目录中的 APK';

  @override
  String get installPush => '局域网推送';

  @override
  String get installPushDesc => '在电脑浏览器上传 APK 到盒子';

  @override
  String get unknownSourcesWarning => '「安装未知应用」权限未开启';

  @override
  String get openSettingsAction => '去开启';

  @override
  String get parentDirectory => '上级目录';

  @override
  String get emptyDirectory => '此目录下没有可安装的 APK';

  @override
  String get apkInfoSection => '应用信息';

  @override
  String get apkLabel => '名称';

  @override
  String get iconLabel => '图标';

  @override
  String get packageNameLabel => '包名';

  @override
  String get versionLabel => '版本';

  @override
  String get versionNumberLabel => '版本号';

  @override
  String get versionNameLabel => '版本名';

  @override
  String get versionCodeLabel => '版本号';

  @override
  String get sizeLabel => '大小';

  @override
  String get sdkLabel => 'SDK（目标/最低）';

  @override
  String get noPermissions => '未声明权限';

  @override
  String get installAction => '安装';

  @override
  String get cancelAction => '取消';

  @override
  String get installingTitle => '正在安装…';

  @override
  String get installWaitConfirm => '等待系统确认，请在弹窗中选择“安装”';

  @override
  String get installSuccessTitle => '安装完成';

  @override
  String get installFailedTitle => '安装失败';

  @override
  String get installHandoffTitle => '已转交系统安装器';

  @override
  String get installHandoffMessage => '请在系统安装界面中完成安装。';

  @override
  String get installHandoffFailed => '系统安装器不可用。';

  @override
  String get failureBlocked => '被系统阻止（可能被设备策略或家长控制限制）';

  @override
  String get failureAborted => '安装已取消';

  @override
  String get failureConflict => '签名或版本冲突，请先卸载旧版本再安装';

  @override
  String get failureIncompatible => '应用与设备不兼容（CPU 架构或系统版本不符）';

  @override
  String get failureInvalid => '安装包无效或已损坏';

  @override
  String get failureStorage => '存储空间不足';

  @override
  String get failureGeneric => '未知错误';

  @override
  String get pushUrlTitle => '在电脑浏览器打开以下地址';

  @override
  String get pushWaiting => '等待上传，请保持此页面打开';

  @override
  String get pushReceiving => '正在接收';

  @override
  String get pushFailedTitle => '服务启动失败';

  @override
  String get pushHintSameLan => '电脑需与盒子在同一局域网';

  @override
  String get readApkFailed => '无法读取安装包信息';

  @override
  String get installTimeout => '等待结果超时，请检查电视上的系统弹窗';

  @override
  String get doneAction => '完成';

  @override
  String permissionsLabel(int count) {
    return '权限（共 $count 项）';
  }

  @override
  String installSuccessBody(String packageName) {
    return '已安装：$packageName';
  }

  @override
  String get systemApps => '常备应用';

  @override
  String get systemAppsDesc => '服务器推荐';

  @override
  String downloadFailedHttp(String code) {
    return '下载失败 HTTP $code';
  }

  @override
  String downloadFailed(String error) {
    return '下载失败：$error';
  }

  @override
  String downloadingProgress(String name, String received, String total) {
    return '下载中 $name  $received$total';
  }

  @override
  String loadFailed(String error) {
    return '加载失败：$error';
  }

  @override
  String get retry => '重试';

  @override
  String get lanPush => '局域网推送';

  @override
  String get restoreBackup => '恢复备份';

  @override
  String get restoreOverwriteWarning => '当前设置将被此备份覆盖';

  @override
  String restoreFailed(String error) {
    return '恢复失败：$error';
  }

  @override
  String get restoreAction => '恢复';

  @override
  String get saveConfig => '保存配置';

  @override
  String get configBackupManager => '配置备份管理';

  @override
  String get uploadApkOrBackup => '上传 APK 或备份文件';

  @override
  String get storagePermissionRequired => '需要存储权限';

  @override
  String get storagePermissionDesc => '导出备份到 内部存储/Download 需要授予存储读写权限。\n\n授权后，即使卸载应用，备份文件也不会丢失。';

  @override
  String get exportToPrivateDir => '导出到私有目录';

  @override
  String get grantAccess => '去授权';

  @override
  String privateDirWarning(String path) {
    return '$path\n\n注意：此为应用私有目录，卸载应用后备份将被删除。';
  }

  @override
  String loadBackupFailed(String error) {
    return '加载备份失败: $error';
  }

  @override
  String get noBackupFiles => '暂无备份文件';

  @override
  String phoneDownloadUrl(String url) {
    return '手机下载: $url/backups（与盒子同一WiFi）';
  }

  @override
  String get phoneDownloadFailed => '手机下载服务启动失败（端口被占用），可在「安装→推送安装」重试';

  @override
  String get phoneDownloadStarting => '手机下载服务启动中…';

  @override
  String get storageAccessWarning => '未授予「所有文件访问权限」，无法读取内部存储的备份';

  @override
  String confirmRestore(String name) {
    return '确定要恢复「$name」吗？\n当前设置将被此备份覆盖。';
  }

  @override
  String get restoreSuccess => '恢复成功';

  @override
  String get restoreSuccessBody => '设置已从备份恢复。';

  @override
  String confirmDelete(String name) {
    return '确定删除「$name」吗？\n删除后不可恢复。';
  }

  @override
  String get deleteAction => '删除';

  @override
  String get deleteBackupTitle => '删除备份';

  @override
  String get exportAction => '导出';

  @override
  String get deleteFailed => '删除失败';

  @override
  String get deleteFailedBody => '无法删除该文件，请检查存储权限。';

  @override
  String get internalStorage => '内部存储';

  @override
  String failedToLoadBackups(String error) {
    return '加载备份失败: $error';
  }

  @override
  String get saveConfiguration => '保存配置';

  @override
  String get storagePermissionExplanation => '导出备份到 内部存储/Download 需要授予「所有文件访问权限」。\n\n授权后，即使卸载应用，备份文件也不会丢失。';

  @override
  String get goAuthorize => '去授权';

  @override
  String get cornerRadiusLabel => '形状';

  @override
  String get colorLabel => '颜色';

  @override
  String get backgroundColorLabel => '背景图案';

  @override
  String get retryLabel => '重试';

  @override
  String get defaultLabel => '默认';

  @override
  String get wallpaperSourceCustom => '用户自定义';

  @override
  String get appliedLabel => '已生效';

  @override
  String get applyFailedLabel => '生效失败';

  @override
  String get applyLabel => '生效';

  @override
  String get currentLabel => '当前';

  @override
  String get wallpaperPreviewHint => '点「换一张」预览新壁纸';

  @override
  String get previewLoadedApplyHint => '已加载预览，点「生效」应用';

  @override
  String get fetchFailedWallpaperUnchanged => '拉取失败，壁纸未变';

  @override
  String get wallpaperCategoryMultiSelect => '壁纸类别（可多选）';

  @override
  String get loadingCategoriesLabel => '正在加载类别…';

  @override
  String get failedToLoadCategories => '未获取到类别，请检查网络';

  @override
  String failedToLoadCategoriesWithError(String error) {
    return '未获取到类别（$error），请检查网络';
  }

  @override
  String get invalidUrlHint => '网址无效：需要 http:// 或 https:// 开头的完整地址';

  @override
  String get screensaverTimeoutLabel => '屏保超时';

  @override
  String get offLabel => '关闭';

  @override
  String minutesCount(String minutes) {
    return '$minutes 分钟';
  }

  @override
  String get themeNameModern => '默认';

  @override
  String get themeNamePremium => '高级';

  @override
  String get themeNameGlow => '光晕';

  @override
  String get themeNameSquircle => '超椭圆';

  @override
  String get themeNameClassic => '经典';

  @override
  String get themeNameMinimal => '极简';

  @override
  String get themeNameCapsule => '胶囊';

  @override
  String get todayWeatherLabel => '今日天气';

  @override
  String todayCondition(String condition) {
    return '今日 $condition';
  }

  @override
  String get noDataLabel => '暂无数据';

  @override
  String get airQualityLabel => '空气质量';

  @override
  String get refreshWeatherLabel => '刷新天气';

  @override
  String get cityDialogTitle => '城市';

  @override
  String get cityInputHint => '如：北京';

  @override
  String weekdayCondition(String weekday, String condition) {
    return '$weekday $condition';
  }

  @override
  String lunarDateLabel(String month, String day) {
    return '农历  $month月$day';
  }

  @override
  String wuxingChongshaLabel(String nayin, String chong, String sha) {
    return '五行: $nayin   冲煞: $chong$sha';
  }

  @override
  String get yiLabel => '宜';

  @override
  String get jiLabel => '忌';

  @override
  String yearMonthFormat(String year, String month) {
    return '$year年$month月';
  }

  @override
  String get calendarWeekday1 => '一';

  @override
  String get calendarWeekday2 => '二';

  @override
  String get calendarWeekday3 => '三';

  @override
  String get calendarWeekday4 => '四';

  @override
  String get calendarWeekday5 => '五';

  @override
  String get calendarWeekday6 => '六';

  @override
  String get calendarWeekday7 => '日';

  @override
  String get weatherClear => '晴';

  @override
  String get weatherPartlyCloudy => '多云';

  @override
  String get weatherOvercast => '阴';

  @override
  String get weatherFog => '雾';

  @override
  String get weatherDrizzle => '毛毛雨';

  @override
  String get weatherFreezingDrizzle => '冻毛毛雨';

  @override
  String get weatherLightRain => '小雨';

  @override
  String get weatherRain => '雨';

  @override
  String get weatherHeavyRain => '大雨';

  @override
  String get weatherFreezingRain => '冻雨';

  @override
  String get weatherLightSnow => '小雪';

  @override
  String get weatherSnow => '雪';

  @override
  String get weatherHeavySnow => '大雪';

  @override
  String get weatherRainShowers => '阵雨';

  @override
  String get weatherHeavyRainShowers => '强阵雨';

  @override
  String get weatherSnowShowers => '阵雪';

  @override
  String get weatherThunderstorm => '雷暴';

  @override
  String get weatherThunderstormHail => '雷暴伴冰雹';

  @override
  String get weatherDefault => '多云';

  @override
  String get aqiGood => '优';

  @override
  String get aqiModerate => '良';

  @override
  String get aqiUnhealthyForSensitive => '轻度污染';

  @override
  String get aqiUnhealthy => '中度污染';

  @override
  String get aqiVeryUnhealthy => '重度污染';

  @override
  String get aqiHazardous => '严重污染';

  @override
  String get weekdayShort1 => '周一';

  @override
  String get weekdayShort2 => '周二';

  @override
  String get weekdayShort3 => '周三';

  @override
  String get weekdayShort4 => '周四';

  @override
  String get weekdayShort5 => '周五';

  @override
  String get weekdayShort6 => '周六';

  @override
  String get weekdayShort7 => '周日';

  @override
  String dateMonthDayFormat(String month, String day) {
    return '$month月$day日';
  }

  @override
  String get weekdayLong1 => '星期一';

  @override
  String get weekdayLong2 => '星期二';

  @override
  String get weekdayLong3 => '星期三';

  @override
  String get weekdayLong4 => '星期四';

  @override
  String get weekdayLong5 => '星期五';

  @override
  String get weekdayLong6 => '星期六';

  @override
  String get weekdayLong7 => '星期日';

  @override
  String screensaverDateFormat(String weekday, String month, String day) {
    return '$weekday  $month月$day日';
  }

  @override
  String get clockStyleMinimalTitle => '简约';

  @override
  String get clockStyleMinimalSubtitle => '纤细优雅的字体（默认）';

  @override
  String get clockStyleBoldTitle => '粗体';

  @override
  String get clockStyleBoldSubtitle => '粗体高可见度字体';

  @override
  String get clockStyleRetroTitle => '复古';

  @override
  String get clockStyleRetroSubtitle => '等宽复古终端风格';

  @override
  String get clockStyleElegantTitle => '优雅';

  @override
  String get clockStyleElegantSubtitle => '经典衬线字体';

  @override
  String get clockStyleNeonTitle => '霓虹';

  @override
  String get clockStyleNeonSubtitle => '超细发光风格';

  @override
  String get clockStylePixelTitle => '像素';

  @override
  String get clockStylePixelSubtitle => '粗体等宽，街机风格';

  @override
  String get clockStyleDigitalTitle => '数码';

  @override
  String get clockStyleDigitalSubtitle => '简洁等宽显示';

  @override
  String get developedByLabel => '由 LeanBitLab 开发';

  @override
  String get aboutAppDescription => '一款专为 Android TV、Google TV 和 Fire TV 设计的快速、私密、可定制的开源启动器。100% 无广告、无追踪。';

  @override
  String get communityLinksLabel => '社区与链接';

  @override
  String get websiteLabel => '官方网站';

  @override
  String get githubRepositoryLabel => 'GitHub 仓库';

  @override
  String get closeLabel => '关闭';

  @override
  String get checkUpdateLabel => '检查更新';

  @override
  String get donateDialogTitle => '支持 LTvLauncher';

  @override
  String get donateScanHint => '用手机相机扫码捐赠：';

  @override
  String get openInBrowserLabel => '在浏览器打开';

  @override
  String get grantUsagePermissionLabel => '授予用量访问权限';

  @override
  String get dataUsageDailyLabel => '今日：';

  @override
  String get dataUsageWeeklyLabel => '本周：';

  @override
  String get dataUsageMonthlyLabel => '本月：';

  @override
  String get serverRecommendedLabel => '服务器推荐';

  @override
  String downloadProgressLabel(String name, String progress) {
    return 'Downloading $name  $progress';
  }

  @override
  String cityCurrent(String city) {
    return '城市：$city';
  }

  @override
  String get about66tvTitle => '关于 66TV';

  @override
  String get about66tvDescription => '66TV是LTvLauncher开源项目的二次开发，具有如下特色：\n1.增加首页概念\n2.增强的壁纸功能\n3.增加应用安装功能\n4.增加原生系统设置调用\n5.增加热播推荐功能';

  @override
  String get urlProbeChecking => '检测中…';

  @override
  String get urlProbeOk => '✅ URL 可以获取图片';

  @override
  String get urlProbeFail => '❌ URL无法获取图片';

  @override
  String get doubanHotMovies => '热播电影';

  @override
  String get doubanHotTvShows => '热播电视剧';

  @override
  String get doubanNoRating => '暂无';

  @override
  String get doubanTvBoxNotFound => '未找到 TVBox，无法搜索';

  @override
  String get doubanDirector => '导演';

  @override
  String get doubanWriters => '编剧';

  @override
  String get doubanCast => '主演';

  @override
  String get doubanGenre => '类型';

  @override
  String get doubanRegion => '制片国家/地区';

  @override
  String get doubanLanguage => '语言';

  @override
  String get doubanRelease => '上映日期';

  @override
  String get doubanDuration => '片长';

  @override
  String get doubanEpisodesInfo => '集数/更新';

  @override
  String get doubanAka => '又名';

  @override
  String get doubanOriginalTitle => '原名';

  @override
  String get doubanImdb => 'IMDb';

  @override
  String get doubanRating => '豆瓣评分';

  @override
  String get doubanRatingCountSuffix => '人评价';

  @override
  String get doubanStarUnit => '星';

  @override
  String get doubanNoDistribution => '暂无评分分布';

  @override
  String doubanBetterThan(String percent, String type) {
    return '好于 $percent% $type';
  }

  @override
  String doubanIntroTitle(String title) {
    return '剧情简介';
  }

  @override
  String get doubanNoIntro => '暂无剧情简介';

  @override
  String get doubanNoPoster => '暂无海报';

  @override
  String get doubanWatch => '观看';

  @override
  String get doubanBack => '返回';

  @override
  String get doubanHint => 'OK：在 TVBox 搜索  |  长按/菜单：详情';

  @override
  String get doubanClose => '关闭';

  @override
  String get appUpdateTitle => '发现新版本';

  @override
  String get appUpdateCurrentLabel => '当前版本';

  @override
  String get appUpdateNewLabel => '新版本';

  @override
  String get appUpdateNotesLabel => '更新内容';

  @override
  String get appUpdateNow => '立即升级';

  @override
  String get appUpdateLater => '以后再说';

  @override
  String get appUpdateDownloading => '正在下载新版本…';

  @override
  String get appUpdateDownloadFailed => '下载失败，请检查网络后重试';

  @override
  String get appUpdateNeedPermission => '升级需要先允许「安装未知应用」权限';

  @override
  String get appUpdateWaitingPermission => '正在等待授权…';
}
