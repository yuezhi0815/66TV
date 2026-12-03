import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get aboutFlauncher => 'אודות LTvLauncher';

  @override
  String get addCategory => 'הוספת קטגוריה';

  @override
  String get addSection => 'הוספת מקטע';

  @override
  String get alphabetical => 'לפי סדר אלפביתי';

  @override
  String get appCardHighlightAnimation => 'אנימציית הדגשת כרטיס אפליקציה';

  @override
  String get appInfo => 'פרטי אפליקציה';

  @override
  String get appKeyClick => 'צליל לחיצה בהקשת מקש';

  @override
  String get applications => 'אפליקציות';

  @override
  String get autoHideAppBar => 'הסתרה אוטומטית של שורת המצב';

  @override
  String get hotRecommendations => 'Hot recommendations';

  @override
  String get liveButton => 'Live button';

  @override
  String get shelltvNeedInstall => 'Playback requires ShellTV (v2.1 or later). Download and install it now?';

  @override
  String get shelltvVersionLow => 'ShellTV version too old. Please upgrade';

  @override
  String get shelltvVersionLowMessage => 'The installed ShellTV is older than 2.0 and cannot play properly. Download the latest version now?';

  @override
  String get shelltvFetchingUrl => 'Fetching download link…';

  @override
  String get shelltvInstalling => 'Installing ShellTV…';

  @override
  String get shelltvDownloading => 'Downloading ShellTV…';

  @override
  String get shelltvUrlFailed => 'Failed to get download link. Check network and retry.';

  @override
  String get shelltvInstallFailed => 'Install failed. Please retry later.';

  @override
  String get shelltvInstallDowngradeFailed => 'A newer ShellTV is already installed. No reinstall needed.';

  @override
  String get shelltvDisabled => 'ShellTV is disabled';

  @override
  String get shelltvDisabledMessage => 'ShellTV is disabled. Enable it in app settings to continue watching.';

  @override
  String get shelltvNeedInstallPermission => 'Unknown-sources permission is off, so ShellTV cannot be installed. Open settings to allow it, then the download continues automatically.';

  @override
  String get shelltvWaitingPermission => 'Waiting for permission…';

  @override
  String get backButtonAction => 'פעולת כפתור חזרה';

  @override
  String get category => 'קטגוריה';

  @override
  String get categories => 'קטגוריות';

  @override
  String get columnCount => 'מספר עמודות';

  @override
  String get date => 'תאריך';

  @override
  String get dateAndTimeFormat => 'תבנית תאריך ושעה';

  @override
  String get delete => 'מחיקה';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'אל תעשה דבר';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'הצגת שומר מסך';

  @override
  String get dialogOptionBackButtonActionShowClock => 'הצגת שעון';

  @override
  String get dialogTextNoFileExplorer => 'נא להתקין סייר קבצים כדי לבחור תמונה.';

  @override
  String get dialogTitleBackButtonAction => 'בחירת פעולת כפתור חזרה';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (קטגוריה)';
  }

  @override
  String formattedDate(String dateString) {
    return 'תאריך מפורמט: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'שעה מפורמטת: $timeString';
  }

  @override
  String get gradient => 'גרדיאנט';

  @override
  String get favoriteApps => 'אפליקציות מועדפות';

  @override
  String get grid => 'רשת';

  @override
  String get height => 'גובה';

  @override
  String get hide => 'הסתרה';

  @override
  String get hiddenApplications => 'אפליקציות מוסתרות';

  @override
  String get launcherSections => 'מקטעים';

  @override
  String get layout => 'פריסה';

  @override
  String get loading => 'טוען...';

  @override
  String get manual => 'ידני';

  @override
  String get modifySection => 'עריכת מקטע';

  @override
  String get mustNotBeEmpty => 'אינו יכול להיות ריק';

  @override
  String get name => 'שם';

  @override
  String get newSection => 'מקטע חדש';

  @override
  String get noDateFormatSpecified => 'לא צוינה תבנית תאריך';

  @override
  String get noTimeFormatSpecified => 'לא צוינה תבנית שעה';

  @override
  String get nonTvApplications => 'אפליקציות שאינן לטלוויזיה';

  @override
  String get open => 'פתיחה';

  @override
  String get orSelectFormatSpecifiers => 'או בחר מזהי תבנית';

  @override
  String get picture => 'תמונה';

  @override
  String removeFrom(String name) {
    return 'הסרה מ-$name';
  }

  @override
  String get renameCategory => 'שינוי שם קטגוריה';

  @override
  String get reorder => 'שינוי סדר';

  @override
  String get row => 'שורה';

  @override
  String get rowHeight => 'גובה שורה';

  @override
  String get save => 'שמירה';

  @override
  String get spacer => 'מרווח';

  @override
  String get spacerMaxHeightRequirement => 'חייב להיות גדול מ-0 וקטן או שווה ל-500';

  @override
  String get statusBar => 'שורת מצב';

  @override
  String get live => 'Live';

  @override
  String get settings => 'הגדרות';

  @override
  String get show => 'הצגה';

  @override
  String get showCategoryTitles => 'הצגת שמות קטגוריות';

  @override
  String get showCategoryAppCount => 'הצגת מספר אפליקציות בקטגוריות';

  @override
  String get themes => 'ערכות נושא';

  @override
  String get hideHighlightOutlineOnHomescreen => 'הסתרת מסגרת הדגשה במסך הבית';

  @override
  String get appSelectorTransitionAnimation => 'אנימציית מעבר בבחירת אפליקציות';

  @override
  String get sort => 'מיון';

  @override
  String get systemSettings => 'הגדרות מערכת';

  @override
  String get developerOptions => 'Developer options';

  @override
  String textAboutDialog(String repoUrl) {
    return 'LTvLauncher הוא מסך בית מותאם אישית בקוד פתוח עבור Android TV, המבוסס על FLauncher.\n\nפותח על ידי LeanBitLab.\nקוד המקור זמין ב-$repoUrl.';
  }

  @override
  String get textEmptyCategory => 'קטגוריה זו ריקה.';

  @override
  String get time => 'שעה';

  @override
  String get titleStatusBarSettingsPage => 'בחירת הפריטים להצגה בשורת המצב';

  @override
  String get tvApplications => 'אפליקציות טלוויזיה';

  @override
  String get type => 'סוג';

  @override
  String get typeInTheDateFormat => 'הקלד את תבנית התאריך';

  @override
  String get typeInTheHourFormat => 'הקלד את תבנית השעה';

  @override
  String get uninstall => 'הסרת התקנה';

  @override
  String get wallpaper => 'טפט';

  @override
  String get wallpaperBlur => 'Blur';

  @override
  String get wallpaperBlurOff => 'Off';

  @override
  String get withEllipsisAddTo => 'הוספה אל...';

  @override
  String get timeBasedWallpaper => 'טפט מבוסס זמן';

  @override
  String get pickDayWallpaper => 'בחירת טפט ליום';

  @override
  String get pickNightWallpaper => 'בחירת טפט ללילה';

  @override
  String get accessibility => 'נגישות';

  @override
  String get defaultLauncherIsDefault => 'LTvLauncher הוא מסך הבית המוגדר כברירת מחדל';

  @override
  String get defaultLauncherNotDefault => 'LTvLauncher אינו מוגדר כמסך הבית כברירת מחדל';

  @override
  String get setAsDefaultLauncher => 'הגדרה כמסך הבית כברירת מחדל';

  @override
  String get defaultLauncherDescription => 'כאשר מוגדר כמסך הבית כברירת מחדל, כפתור הבית תמיד יחזיר אל LTvLauncher. הטלוויזיה גם תופעל ישירות לתוך LTvLauncher.';

  @override
  String get inputs => 'כניסות';

  @override
  String get inputSources => 'מקורות קלט';

  @override
  String get backupAndRestore => 'גיבוי ושחזור';

  @override
  String get exportBackup => 'ייצוא גיבוי';

  @override
  String get importBackup => 'ייבוא גיבוי';

  @override
  String exportSuccess(String path) {
    return 'הגיבוי יוצא בהצלחה אל $path';
  }

  @override
  String get importSuccess => 'הגיבוי יובא בהצלחה';

  @override
  String get importConfirm => 'האם אתה בטוח שברצונך לייבא את הגיבוי? פעולה זו תחליף את ההגדרות והפריסה הנוכחיות שלך.';

  @override
  String importError(String error) {
    return 'ייבוא הגיבוי נכשל: $error';
  }

  @override
  String exportError(String error) {
    return 'ייצוא הגיבוי נכשל: $error';
  }

  @override
  String get shareBackup => 'שיתוף גיבוי';

  @override
  String get shareBackupDescription => 'שיתוף הגיבוי עם מכשירים אחרים ברשת המקומית';

  @override
  String get stopSharing => 'הפסקת שיתוף';

  @override
  String get localNetworkSharingActive => 'שיתוף ברשת המקומית פעיל!';

  @override
  String get localNetworkSharingInstructions => 'חבר מכשיר נוסף לאותה רשת Wi-Fi ופתח את הכתובת הבאה בדפדפן האינטרנט:';

  @override
  String get localNetworkSharingDetails => 'כאן תוכל להוריד את הגדרות ופריסת הטלוויזיה שלך או להעלות קובץ גיבוי בחזרה לטלוויזיה זו.';

  @override
  String failedToStartServer(String error) {
    return 'הפעלת שרת השיתוף נכשלה: $error';
  }

  @override
  String get notificationBell => 'פעמון התראות';

  @override
  String get autoHideNotificationBell => 'הסתרה אוטומטית של פעמון ההתראות';

  @override
  String get continueWatching => 'המשך צפייה';

  @override
  String get showContinueWatchingOnHome => 'הצגת \'המשך צפייה\' במסך הבית';

  @override
  String get permissionDeniedContinueWatching => 'נדרשת הרשאה להצגת \'המשך צפייה\'';

  @override
  String get interface => 'ממשק';

  @override
  String get system => 'מערכת';

  @override
  String get accentColor => 'צבע הדגשה';

  @override
  String get miscellaneous => 'שונות';

  @override
  String get brightnessScheduler => 'מתזמן בהירות';

  @override
  String get screensaverSettings => 'הגדרות שומר מסך';

  @override
  String get screensaverClockStyle => 'סגנון שעון שומר מסך';

  @override
  String get screensaverAnimation => 'אנימציית שומר מסך';

  @override
  String get screensaverAnimationBounce => 'הקפצת DVD';

  @override
  String get screensaverAnimationBounceSubtitle => 'הקפצה קלאסית של לוגו DVD מרחף עם שינויי צבע בקירות';

  @override
  String get screensaverAnimationFade => 'עמעום מינימלי';

  @override
  String get screensaverAnimationFadeSubtitle => 'עמעום חלק פנימה והחוצה במיקומים חדשים';

  @override
  String get screensaverAnimationScatter => 'פיזור תווים';

  @override
  String get screensaverAnimationScatterSubtitle => 'תווים קופצים ומשעשעים';

  @override
  String get dataUsagePeriod => 'תקופת שימוש בנתונים';

  @override
  String get notificationAccess => 'גישה להתראות';

  @override
  String get notificationAccessPrompt => 'Notification access needs to be enabled in system settings. Open settings now?';

  @override
  String get granted => 'אושר';

  @override
  String get permissionRequired => 'נדרשת הרשאה';

  @override
  String get systemWidePopupAlert => 'התראת חלון קופץ בכלל המערכת';

  @override
  String get overlayPermissionRequired => 'נדרשת הרשאת תצוגה מעל יישומים אחרים (Overlay)';

  @override
  String get enabled => 'מופעל';

  @override
  String get notEnabled => 'Not set';

  @override
  String get disabled => 'מושבת';

  @override
  String get showAppNamesBelowIcons => 'הצגת שמות אפליקציות מתחת לסמלים';

  @override
  String get dataUsage => 'שימוש בנתונים';

  @override
  String get networkIndicator => 'מחוון רשת';

  @override
  String get homeButtonFix => 'תיקון כפתור הבית (Google TV)';

  @override
  String get startOnBoot => 'הפעלה בעת אתחול המכשיר (Google TV / Fire TV)';

  @override
  String get appLanguage => 'שפה';

  @override
  String get systemDefault => 'ברירת מחדל של המערכת';

  @override
  String get english => 'אנגלית';

  @override
  String get spanish => 'ספרדית';

  @override
  String get ukrainian => 'אוקראינית';

  @override
  String get chinese => 'סינית';

  @override
  String get french => 'צרפתית';

  @override
  String get german => 'גרמנית';

  @override
  String get japanese => 'יפנית';

  @override
  String get portuguese => 'פורטוגזית';

  @override
  String get russian => 'רוסית';

  @override
  String get italian => 'איטלקית';

  @override
  String get hindi => 'הינדי';

  @override
  String get korean => 'קוריאנית';

  @override
  String get arabic => 'ערבית';

  @override
  String get turkish => 'טורקית';

  @override
  String get slovenian => 'סלובנית';

  @override
  String get hebrew => 'עברית';

  @override
  String get hidePersistentNotifications => 'הסתרת התראות קבועות';

  @override
  String get hidePersistentNotificationsDesc => 'הסתרת התראות מערכת והתראות מתמשכות של שירותי רקע';

  @override
  String get blockedNotificationApps => 'אפליקציות חסומות';

  @override
  String get blockAppNotifications => 'חסימת התראות';

  @override
  String get unblockAppNotifications => 'ביטול חסימת התראות';

  @override
  String get noBlockedApps => 'אין אפליקציות חסומות';

  @override
  String get persistentNotification => 'קבוע';

  @override
  String get unblockAll => 'ביטול כל החסימות';

  @override
  String get weather => 'מזג אוויר';

  @override
  String get showWeatherWarnings => 'הצגת התראות מזג אוויר וגשם';

  @override
  String get temperatureUnit => 'יחידת טמפרטורה';

  @override
  String get celsius => 'צלזיוס (°C)';

  @override
  String get fahrenheit => 'פרנהייט (°F)';

  @override
  String get breezyWeatherSetupHint => 'יש להתקין את Breezy Weather ולהפעיל את \'Local data sharing\' / \'Gadgetbridge\' בהגדרות שלו כדי לראות התראות מזג אוויר וגשם.';

  @override
  String get displayAndScreensaver => 'תצוגה ושומר מסך';

  @override
  String get notifications => 'התראות';

  @override
  String get continueWatchingDescription => 'הצגת סרטים ותוכניות טלוויזיה שנצפו לאחרונה מאפליקציות נתמכות במסך הבית שלך';

  @override
  String get continueWatchingPermissionDesc => 'נדרשת הרשאה מיוחדת לקריאת היסטוריית צפייה מאפליקציות טלוויזיה. ניתן להעניק אותה באמצעות הכפתור למטה או דרך ADB:';

  @override
  String get requestPermission => 'בקשת הרשאה';

  @override
  String get dismiss => 'התעלמות';

  @override
  String get openApp => 'פתיחה';

  @override
  String get notificationOptions => 'אפשרויות התראה';

  @override
  String get noBlockedAppsDesc => 'כל האפליקציות מורשות כרגע להציג התראות';

  @override
  String get notificationsAllowed => 'התראות מורשות';

  @override
  String get notificationsBlocked => 'התראות חסומות';

  @override
  String get dpadDismissHint => 'שמאל: התעלמות • אישור: אפשרויות';

  @override
  String get autoAddNewApps => 'הוספת אפליקציות חדשות שהותקנו למסך הבית';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get accessibilityPermission => 'Accessibility Permission';

  @override
  String get addToCategory => 'Add to Category';

  @override
  String get allHiddenProgramsRestored => 'All hidden programs restored';

  @override
  String get appsWithContinueWatching => 'Apps with Continue Watching';

  @override
  String get cardSize => 'Card Size';

  @override
  String get clearCustomBanner => 'Clear Custom Banner';

  @override
  String get customName => 'Custom Name';

  @override
  String get customNameEllipsis => 'Custom...';

  @override
  String get selectName => 'Select a name';

  @override
  String get sectionFavorites => 'Favorites';

  @override
  String get sectionMoviesShows => 'Movies & Shows';

  @override
  String get sectionMusic => 'Music';

  @override
  String get sectionGames => 'Games';

  @override
  String get sectionEntertainment => 'Entertainment';

  @override
  String get sectionLiveTv => 'Live TV';

  @override
  String get sectionSports => 'Sports';

  @override
  String get sectionNews => 'News';

  @override
  String get sectionTools => 'Tools';

  @override
  String get episodeVideoDetails => 'Episode & Video Details';

  @override
  String failedToClearBanner(String error) {
    return 'Failed to clear banner: $error';
  }

  @override
  String failedToSetBanner(String error) {
    return 'Failed to set banner: $error';
  }

  @override
  String get hideNearlyFinished => 'Hide Nearly Finished';

  @override
  String get lastUsed => 'Last Used';

  @override
  String get maximumItems => 'Maximum Items';

  @override
  String get notificationAccessAdb => 'Notification Access (ADB Required)';

  @override
  String get openAppInfo => 'Open App Info';

  @override
  String get overlayPermission => 'Overlay Permission';

  @override
  String get playResume => 'Play / Resume';

  @override
  String get playbackPercentage => 'Playback Percentage';

  @override
  String get playbackProgressBar => 'Playback Progress Bar';

  @override
  String get setCustomBanner => 'Set Custom Banner';

  @override
  String get watchNextAccessAdb => 'Watch Next Access (ADB Required)';

  @override
  String get clearAll => 'Clear All';

  @override
  String get exportFailed => 'Export Failed';

  @override
  String get exportSuccessTitle => 'Export Success';

  @override
  String get importLabel => 'Import';

  @override
  String get importFailed => 'Import Failed';

  @override
  String get importSuccessTitle => 'Import Success';

  @override
  String get shareFailed => 'Share Failed';

  @override
  String get noBackupFilesFound => 'No backup files found.';

  @override
  String failedToShareBackup(String error) {
    return 'Failed to share backup: $error';
  }

  @override
  String get supportAndDonate => 'Support & Donate';

  @override
  String get addToFavorites => 'Add to Fav';

  @override
  String get removeFromFavorites => 'Remove from Fav';

  @override
  String get autoUpdateWallpaper => 'Auto-update wallpaper';

  @override
  String get wallpaperUpdateInterval => 'Update interval';

  @override
  String get intervalMinute => '1 minute';

  @override
  String get intervalNever => 'Never';

  @override
  String intervalMinutes(int count) {
    return '$count minutes';
  }

  @override
  String get reorderSectionsHint => 'Select with ◄ / ► then use ▲ / ▼ to reorder';

  @override
  String get notificationAccessInstructions => 'Android TV does not provide a system settings screen for \"Notification Access\" (listening to notifications from other apps).\n\nNote: Enabling \"Show notifications\" in TV App Settings only controls outgoing notifications from this app, not Notification Access.\n\nTo grant Notification Access, connect your TV via ADB and run:';

  @override
  String get overlayPermissionInstructions => 'On this device, the Overlay Permission settings screen could not be opened automatically.\n\nTo enable overlay popups, grant permission manually via ADB from a computer connected to the TV:';

  @override
  String get wallpaperSource => 'Wallpaper source';

  @override
  String get wallpaperSourceUrl => 'URL';

  @override
  String get wallpaperSourceFolder => 'Local folder';

  @override
  String get wallpaperUrl => 'Wallpaper URL';

  @override
  String get wallpaperFolderPath => 'Folder path';

  @override
  String wallpaperFolderImages(int count) {
    return '$count images';
  }

  @override
  String get wallpaperFolderInvalid => 'Folder not found or contains no images';

  @override
  String get browseFolders => 'Browse folders';

  @override
  String get selectThisFolder => 'Use this folder';

  @override
  String get parentFolder => 'Parent folder';

  @override
  String get wallpaperChannelHome => 'Wallpaper (home page)';

  @override
  String get wallpaperChannelApps => 'Background (apps page)';

  @override
  String get wallpaperChannelScreensaver => 'Screensaver';

  @override
  String get wallpaperSourceBuiltin => 'Built-in';

  @override
  String get wallpaperSourceNone => 'None (tone only)';

  @override
  String get manualSelectImage => 'Pick an image';

  @override
  String get nextImage => 'Next image';

  @override
  String get autoUpdateBackground => 'Auto-switch background';

  @override
  String get backgroundUpdateInterval => 'Switch interval';

  @override
  String get screensaverUpdateInterval => 'Image switch interval';

  @override
  String get imageUpdateFailed => 'No image applied (check the source)';

  @override
  String get imageApplied => 'Image updated';

  @override
  String get screensaverNote => 'The screensaver always rotates images automatically.';

  @override
  String get wallpaperUrlEditingHint => 'OK to edit, BACK to finish';

  @override
  String get wallpaperUrlHint => 'http://... or https://...';

  @override
  String get wallpaperHomeSection => 'Home';

  @override
  String get wallpaperAppsSection => 'Apps page';

  @override
  String get installTitle => 'Install app';

  @override
  String get installStorageAccessRequired => 'Storage access permission is required to browse files';

  @override
  String get installGrantAccess => 'Grant access';

  @override
  String get installLocal => 'Install from storage';

  @override
  String get installLocalDesc => 'Browse APK files on this device';

  @override
  String get installPush => 'LAN push';

  @override
  String get installPushDesc => 'Upload an APK from a computer browser';

  @override
  String get unknownSourcesWarning => 'Unknown sources off';

  @override
  String get openSettingsAction => 'Open settings';

  @override
  String get parentDirectory => 'Parent directory';

  @override
  String get emptyDirectory => 'No APK files in this directory';

  @override
  String get apkInfoSection => 'App info';

  @override
  String get apkLabel => 'Name';

  @override
  String get iconLabel => 'Icon';

  @override
  String get packageNameLabel => 'Package name';

  @override
  String get versionLabel => 'Version';

  @override
  String get versionNumberLabel => 'Version number';

  @override
  String get versionNameLabel => 'Version name';

  @override
  String get versionCodeLabel => 'Version code';

  @override
  String get sizeLabel => 'Size';

  @override
  String get sdkLabel => 'SDK (target/min)';

  @override
  String get noPermissions => 'No permissions declared';

  @override
  String get installAction => 'Install';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get installingTitle => 'Installing…';

  @override
  String get installWaitConfirm => 'Waiting for system confirmation…';

  @override
  String get installSuccessTitle => 'Installation complete';

  @override
  String get installFailedTitle => 'Installation failed';

  @override
  String get installHandoffTitle => 'Handed off to system installer';

  @override
  String get installHandoffMessage => 'Please finish the installation in the system installer screen.';

  @override
  String get installHandoffFailed => 'System installer is unavailable.';

  @override
  String get failureBlocked => 'Blocked by system policy';

  @override
  String get failureAborted => 'Installation cancelled';

  @override
  String get failureConflict => 'Signature or version conflict — uninstall the old version first';

  @override
  String get failureIncompatible => 'App incompatible with this device';

  @override
  String get failureInvalid => 'Invalid or corrupted APK';

  @override
  String get failureStorage => 'Not enough storage space';

  @override
  String get failureGeneric => 'Unknown error';

  @override
  String get pushUrlTitle => 'Open this address in your computer\'s browser';

  @override
  String get pushWaiting => 'Waiting for upload — keep this page open';

  @override
  String get pushReceiving => 'Receiving';

  @override
  String get pushFailedTitle => 'Server failed to start';

  @override
  String get pushHintSameLan => 'Your computer must be on the same network as the box';

  @override
  String get readApkFailed => 'Failed to read APK info';

  @override
  String get installTimeout => 'Timed out waiting for result — check the system dialog on TV';

  @override
  String get doneAction => 'Done';

  @override
  String permissionsLabel(int count) {
    return 'Permissions ($count)';
  }

  @override
  String installSuccessBody(String packageName) {
    return 'Installed: $packageName';
  }

  @override
  String get systemApps => 'System Apps';

  @override
  String get systemAppsDesc => 'Server recommended';

  @override
  String downloadFailedHttp(String code) {
    return 'Download failed (HTTP $code)';
  }

  @override
  String downloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String downloadingProgress(String name, String received, String total) {
    return 'Downloading $name  $received$total';
  }

  @override
  String loadFailed(String error) {
    return 'Load failed: $error';
  }

  @override
  String get retry => 'Retry';

  @override
  String get lanPush => 'LAN Push';

  @override
  String get restoreBackup => 'Restore Backup';

  @override
  String get restoreOverwriteWarning => 'Current settings will be overwritten';

  @override
  String restoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get restoreAction => 'Restore';

  @override
  String get saveConfig => 'Save Config';

  @override
  String get configBackupManager => 'Config Backup Manager';

  @override
  String get uploadApkOrBackup => 'Upload APK or backup';

  @override
  String get storagePermissionRequired => 'Storage Permission Required';

  @override
  String get storagePermissionDesc => 'Saving backups to Internal Storage/Download requires storage read/write permission.\n\nOnce granted, backups survive app uninstall.';

  @override
  String get exportToPrivateDir => 'Export to private dir';

  @override
  String get grantAccess => 'Grant';

  @override
  String privateDirWarning(String path) {
    return '$path\n\nNote: this is the app\'s private directory; backups are deleted when the app is uninstalled.';
  }

  @override
  String loadBackupFailed(String error) {
    return 'Failed to load backups: $error';
  }

  @override
  String get noBackupFiles => 'No backup files';

  @override
  String phoneDownloadUrl(String url) {
    return 'Download on phone: $url/backups (same WiFi as the box)';
  }

  @override
  String get phoneDownloadFailed => 'Phone download server failed (port busy). Retry via Install → Push.';

  @override
  String get phoneDownloadStarting => 'Phone download server starting…';

  @override
  String get storageAccessWarning => 'Missing \"All files access\" permission; cannot read backups in internal storage';

  @override
  String confirmRestore(String name) {
    return 'Restore \"$name\"?\nCurrent settings will be overwritten.';
  }

  @override
  String get restoreSuccess => 'Restore successful';

  @override
  String get restoreSuccessBody => 'Settings restored from backup.';

  @override
  String confirmDelete(String name) {
    return 'Delete \"$name\"?\nThis cannot be undone.';
  }

  @override
  String get deleteAction => 'Delete';

  @override
  String get deleteBackupTitle => 'Delete Backup';

  @override
  String get exportAction => 'Export';

  @override
  String get deleteFailed => 'Delete failed';

  @override
  String get deleteFailedBody => 'Cannot delete this file. Check storage permission.';

  @override
  String get internalStorage => 'Internal Storage';

  @override
  String failedToLoadBackups(String error) {
    return 'Failed to load backups: $error';
  }

  @override
  String get saveConfiguration => 'Save Configuration';

  @override
  String get storagePermissionExplanation => 'Exporting backups to Internal Storage/Download requires \"All files access\".\n\nOnce granted, backups will survive app uninstall.';

  @override
  String get goAuthorize => 'Grant Access';

  @override
  String get cornerRadiusLabel => 'Shape';

  @override
  String get colorLabel => 'Color';

  @override
  String get backgroundColorLabel => 'Background Pattern';

  @override
  String get retryLabel => 'Retry';

  @override
  String get defaultLabel => 'Default';

  @override
  String get wallpaperSourceCustom => 'Custom';

  @override
  String get appliedLabel => 'Applied';

  @override
  String get applyFailedLabel => 'Apply failed';

  @override
  String get applyLabel => 'Apply';

  @override
  String get currentLabel => 'Current';

  @override
  String get wallpaperPreviewHint => 'Tap \"Next\" to preview a new wallpaper';

  @override
  String get previewLoadedApplyHint => 'Preview loaded, tap Apply to use';

  @override
  String get fetchFailedWallpaperUnchanged => 'Fetch failed, wallpaper unchanged';

  @override
  String get wallpaperCategoryMultiSelect => 'Wallpaper Categories (multi-select)';

  @override
  String get loadingCategoriesLabel => 'Loading categories…';

  @override
  String get failedToLoadCategories => 'Failed to load categories, check your network';

  @override
  String failedToLoadCategoriesWithError(String error) {
    return 'Failed to load categories ($error), check your network';
  }

  @override
  String get invalidUrlHint => 'Invalid URL: must be a full address starting with http:// or https://';

  @override
  String get screensaverTimeoutLabel => 'Screensaver Timeout';

  @override
  String get offLabel => 'Off';

  @override
  String minutesCount(String minutes) {
    return '$minutes min';
  }

  @override
  String get themeNameModern => 'Default';

  @override
  String get themeNamePremium => 'Premium';

  @override
  String get themeNameGlow => 'Glow';

  @override
  String get themeNameSquircle => 'Squircle';

  @override
  String get themeNameClassic => 'Classic';

  @override
  String get themeNameMinimal => 'Minimal';

  @override
  String get themeNameCapsule => 'Capsule';

  @override
  String get todayWeatherLabel => 'Today\'s Weather';

  @override
  String todayCondition(String condition) {
    return 'Today: $condition';
  }

  @override
  String get noDataLabel => 'No data';

  @override
  String get airQualityLabel => 'Air Quality';

  @override
  String get refreshWeatherLabel => 'Refresh Weather';

  @override
  String get cityDialogTitle => 'City';

  @override
  String get cityInputHint => 'e.g. Beijing';

  @override
  String weekdayCondition(String weekday, String condition) {
    return '$weekday $condition';
  }

  @override
  String lunarDateLabel(String month, String day) {
    return 'Lunar $month-$day';
  }

  @override
  String wuxingChongshaLabel(String nayin, String chong, String sha) {
    return 'Elements: $nayin   Clash: $chong$sha';
  }

  @override
  String get yiLabel => 'Good';

  @override
  String get jiLabel => 'Avoid';

  @override
  String yearMonthFormat(String year, String month) {
    return '$year/$month';
  }

  @override
  String get calendarWeekday1 => 'M';

  @override
  String get calendarWeekday2 => 'T';

  @override
  String get calendarWeekday3 => 'W';

  @override
  String get calendarWeekday4 => 'T';

  @override
  String get calendarWeekday5 => 'F';

  @override
  String get calendarWeekday6 => 'S';

  @override
  String get calendarWeekday7 => 'S';

  @override
  String get weatherClear => 'Clear';

  @override
  String get weatherPartlyCloudy => 'Partly Cloudy';

  @override
  String get weatherOvercast => 'Overcast';

  @override
  String get weatherFog => 'Fog';

  @override
  String get weatherDrizzle => 'Drizzle';

  @override
  String get weatherFreezingDrizzle => 'Freezing Drizzle';

  @override
  String get weatherLightRain => 'Light Rain';

  @override
  String get weatherRain => 'Rain';

  @override
  String get weatherHeavyRain => 'Heavy Rain';

  @override
  String get weatherFreezingRain => 'Freezing Rain';

  @override
  String get weatherLightSnow => 'Light Snow';

  @override
  String get weatherSnow => 'Snow';

  @override
  String get weatherHeavySnow => 'Heavy Snow';

  @override
  String get weatherRainShowers => 'Rain Showers';

  @override
  String get weatherHeavyRainShowers => 'Heavy Rain Showers';

  @override
  String get weatherSnowShowers => 'Snow Showers';

  @override
  String get weatherThunderstorm => 'Thunderstorm';

  @override
  String get weatherThunderstormHail => 'Thunderstorm with Hail';

  @override
  String get weatherDefault => 'Cloudy';

  @override
  String get aqiGood => 'Good';

  @override
  String get aqiModerate => 'Moderate';

  @override
  String get aqiUnhealthyForSensitive => 'Unhealthy for Sensitive Groups';

  @override
  String get aqiUnhealthy => 'Unhealthy';

  @override
  String get aqiVeryUnhealthy => 'Very Unhealthy';

  @override
  String get aqiHazardous => 'Hazardous';

  @override
  String get weekdayShort1 => 'Mon';

  @override
  String get weekdayShort2 => 'Tue';

  @override
  String get weekdayShort3 => 'Wed';

  @override
  String get weekdayShort4 => 'Thu';

  @override
  String get weekdayShort5 => 'Fri';

  @override
  String get weekdayShort6 => 'Sat';

  @override
  String get weekdayShort7 => 'Sun';

  @override
  String dateMonthDayFormat(String month, String day) {
    return '$month/$day';
  }

  @override
  String get weekdayLong1 => 'Monday';

  @override
  String get weekdayLong2 => 'Tuesday';

  @override
  String get weekdayLong3 => 'Wednesday';

  @override
  String get weekdayLong4 => 'Thursday';

  @override
  String get weekdayLong5 => 'Friday';

  @override
  String get weekdayLong6 => 'Saturday';

  @override
  String get weekdayLong7 => 'Sunday';

  @override
  String screensaverDateFormat(String weekday, String month, String day) {
    return '$weekday  $month/$day';
  }

  @override
  String get clockStyleMinimalTitle => 'Minimal';

  @override
  String get clockStyleMinimalSubtitle => 'Thin, elegant font (Default)';

  @override
  String get clockStyleBoldTitle => 'Bold';

  @override
  String get clockStyleBoldSubtitle => 'Thick, highly visible font';

  @override
  String get clockStyleRetroTitle => 'Retro';

  @override
  String get clockStyleRetroSubtitle => 'Monospaced, retro terminal style';

  @override
  String get clockStyleElegantTitle => 'Elegant';

  @override
  String get clockStyleElegantSubtitle => 'Classic serif typeface';

  @override
  String get clockStyleNeonTitle => 'Neon';

  @override
  String get clockStyleNeonSubtitle => 'Ultra-thin, glowing style';

  @override
  String get clockStylePixelTitle => 'Pixel';

  @override
  String get clockStylePixelSubtitle => 'Bold monospaced, arcade feel';

  @override
  String get clockStyleDigitalTitle => 'Digital';

  @override
  String get clockStyleDigitalSubtitle => 'Clean monospaced display';

  @override
  String get developedByLabel => 'Developed by LeanBitLab';

  @override
  String get aboutAppDescription => 'A fast, private, and customizable open-source launcher designed for Android TV, Google TV, and Fire TV. 100% ad-free and tracker-free.';

  @override
  String get communityLinksLabel => 'Community & Links';

  @override
  String get websiteLabel => 'Website';

  @override
  String get githubRepositoryLabel => 'GitHub Repository';

  @override
  String get closeLabel => 'Close';

  @override
  String get checkUpdateLabel => 'Check for Updates';

  @override
  String get donateDialogTitle => 'Support LTvLauncher';

  @override
  String get donateScanHint => 'Scan with your phone camera to donate:';

  @override
  String get openInBrowserLabel => 'Open in Browser';

  @override
  String get grantUsagePermissionLabel => 'Grant Usage Permission';

  @override
  String get dataUsageDailyLabel => 'Daily: ';

  @override
  String get dataUsageWeeklyLabel => 'Weekly: ';

  @override
  String get dataUsageMonthlyLabel => 'Monthly: ';

  @override
  String get serverRecommendedLabel => 'Server Recommended';

  @override
  String downloadProgressLabel(String name, String progress) {
    return 'Downloading $name  $progress';
  }

  @override
  String cityCurrent(String city) {
    return 'City: $city';
  }

  @override
  String get about66tvTitle => 'About 66TV';

  @override
  String get about66tvDescription => '66TV is a fork of the LTvLauncher open-source project with the following enhancements:\n1. Home screen concept\n2. Enhanced wallpaper features\n3. App installation\n4. Native system settings integration\n5. Hot recommendations';

  @override
  String get urlProbeChecking => 'Checking…';

  @override
  String get urlProbeOk => '✅ URL returns an image';

  @override
  String get urlProbeFail => '❌ URL unreachable or not an image';

  @override
  String get doubanHotMovies => 'Hot Movies';

  @override
  String get doubanHotTvShows => 'Hot TV Shows';

  @override
  String get doubanNoRating => 'N/A';

  @override
  String get doubanTvBoxNotFound => 'TVBox not found, cannot search';

  @override
  String get doubanDirector => 'Director';

  @override
  String get doubanWriters => 'Writers';

  @override
  String get doubanCast => 'Cast';

  @override
  String get doubanGenre => 'Genre';

  @override
  String get doubanRegion => 'Country/Region';

  @override
  String get doubanLanguage => 'Language';

  @override
  String get doubanRelease => 'Release Date';

  @override
  String get doubanDuration => 'Runtime';

  @override
  String get doubanEpisodesInfo => 'Episodes';

  @override
  String get doubanAka => 'Also Known As';

  @override
  String get doubanOriginalTitle => 'Original Title';

  @override
  String get doubanImdb => 'IMDb';

  @override
  String get doubanRating => 'Douban Rating';

  @override
  String get doubanRatingCountSuffix => ' ratings';

  @override
  String get doubanStarUnit => 'star';

  @override
  String get doubanNoDistribution => 'No rating distribution';

  @override
  String doubanBetterThan(String percent, String type) {
    return 'Better than $percent% of $type';
  }

  @override
  String doubanIntroTitle(String title) {
    return 'Synopsis';
  }

  @override
  String get doubanNoIntro => 'No synopsis available';

  @override
  String get doubanNoPoster => 'No poster';

  @override
  String get doubanWatch => 'Watch';

  @override
  String get doubanBack => 'Back';

  @override
  String get doubanHint => 'OK: search in TVBox  |  Long press / menu: details';

  @override
  String get doubanClose => 'Close';

  @override
  String get appUpdateTitle => 'New version available';

  @override
  String get appUpdateCurrentLabel => 'Current version';

  @override
  String get appUpdateNewLabel => 'New version';

  @override
  String get appUpdateNotesLabel => 'What\'s new';

  @override
  String get appUpdateNow => 'Upgrade now';

  @override
  String get appUpdateLater => 'Later';

  @override
  String get appUpdateDownloading => 'Downloading update…';

  @override
  String get appUpdateDownloadFailed => 'Download failed. Check your network and retry.';

  @override
  String get appUpdateNeedPermission => 'Upgrade requires the \"install unknown apps\" permission.';

  @override
  String get appUpdateWaitingPermission => 'Waiting for permission…';
}
