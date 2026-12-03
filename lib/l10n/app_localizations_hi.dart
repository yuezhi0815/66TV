import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get aboutFlauncher => 'LTvLauncher के बारे में';

  @override
  String get addCategory => 'श्रेणी जोड़ें';

  @override
  String get addSection => 'अनुभाग जोड़ें';

  @override
  String get alphabetical => 'वर्णानुक्रम';

  @override
  String get appCardHighlightAnimation => 'ऐप कार्ड हाइलाइट एनिमेशन';

  @override
  String get appInfo => 'ऐप जानकारी';

  @override
  String get appKeyClick => 'कुंजी दबाने पर क्लिक ध्वनि';

  @override
  String get applications => 'एप्लिकेशन';

  @override
  String get autoHideAppBar => 'स्टेटस बार को स्वचालित रूप से छिपाएं';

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
  String get backButtonAction => 'बैक बटन एक्शन';

  @override
  String get category => 'श्रेणी';

  @override
  String get categories => 'श्रेणियाँ';

  @override
  String get columnCount => 'कॉलम संख्या';

  @override
  String get date => 'दिनांक';

  @override
  String get dateAndTimeFormat => 'दिनांक और समय प्रारूप';

  @override
  String get delete => 'हटाएं';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'कुछ न करें';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'स्क्रीनसेवर दिखाएं';

  @override
  String get dialogOptionBackButtonActionShowClock => 'घड़ी दिखाएं';

  @override
  String get dialogTextNoFileExplorer => 'कृपया चित्र चुनने के लिए फ़ाइल एक्सप्लोरर इंस्टॉल करें।';

  @override
  String get dialogTitleBackButtonAction => 'बैक बटन एक्शन चुनें';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (श्रेणी)';
  }

  @override
  String formattedDate(String dateString) {
    return 'फ़ॉर्मेट किया गया दिनांक: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'फ़ॉर्मेट किया गया समय: $timeString';
  }

  @override
  String get gradient => 'ग्रेडिएंट';

  @override
  String get favoriteApps => 'पसंदीदा ऐप्स';

  @override
  String get grid => 'ग्रिड';

  @override
  String get height => 'ऊंचाई';

  @override
  String get hide => 'छिपाएं';

  @override
  String get hiddenApplications => 'छिपे हुए ऐप्स';

  @override
  String get launcherSections => 'अनुभाग';

  @override
  String get layout => 'लेआउट';

  @override
  String get loading => 'लोड हो रहा है';

  @override
  String get manual => 'मैनुअल';

  @override
  String get modifySection => 'अनुभाग संशोधित करें';

  @override
  String get mustNotBeEmpty => 'खाली नहीं होना चाहिए';

  @override
  String get name => 'नाम';

  @override
  String get newSection => 'नया अनुभाग';

  @override
  String get noDateFormatSpecified => 'कोई दिनांक प्रारूप निर्दिष्ट नहीं';

  @override
  String get noTimeFormatSpecified => 'कोई समय प्रारूप निर्दिष्ट नहीं';

  @override
  String get nonTvApplications => 'गैर-टीवी ऐप्स';

  @override
  String get open => 'खोलें';

  @override
  String get orSelectFormatSpecifiers => 'या प्रारूप निर्दिष्टकर्ता चुनें';

  @override
  String get picture => 'चित्र';

  @override
  String removeFrom(String name) {
    return '$name से हटाएं';
  }

  @override
  String get renameCategory => 'श्रेणी का नाम बदलें';

  @override
  String get reorder => 'पुन: व्यवस्थित करें';

  @override
  String get row => 'पंक्ति';

  @override
  String get rowHeight => 'पंक्ति की ऊंचाई';

  @override
  String get save => 'सहेजें';

  @override
  String get spacer => 'स्पेसर';

  @override
  String get spacerMaxHeightRequirement => '0 से अधिक और 500 से कम या बराबर होना चाहिए';

  @override
  String get statusBar => 'स्टेटस बार';

  @override
  String get live => 'Live';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get show => 'दिखाएं';

  @override
  String get showCategoryTitles => 'श्रेणी शीर्षक दिखाएं';

  @override
  String get showCategoryAppCount => 'श्रेणियों में ऐप की संख्या दिखाएं';

  @override
  String get themes => 'थीम';

  @override
  String get hideHighlightOutlineOnHomescreen => 'होम स्क्रीन पर हाइलाइट आउटलाइन छिपाएं';

  @override
  String get appSelectorTransitionAnimation => 'ऐप सेलेक्टर ट्रांज़िशन एनिमेशन';

  @override
  String get sort => 'क्रमबद्ध करें';

  @override
  String get systemSettings => 'सिस्टम सेटिंग्स';

  @override
  String get developerOptions => 'Developer options';

  @override
  String textAboutDialog(String repoUrl) {
    return 'LTvLauncher FLauncher पर आधारित Android TV के लिए एक अनुकूलित ओपन-सोर्स लॉन्चर है।\n\nLeanBitLab द्वारा विकसित।\nस्रोत कोड $repoUrl पर उपलब्ध है।';
  }

  @override
  String get textEmptyCategory => 'यह श्रेणी खाली है।';

  @override
  String get time => 'समय';

  @override
  String get titleStatusBarSettingsPage => 'चुनें कि स्टेटस बार में क्या दिखाना है';

  @override
  String get tvApplications => 'टीवी ऐप्स';

  @override
  String get type => 'प्रकार';

  @override
  String get typeInTheDateFormat => 'दिनांक प्रारूप टाइप करें';

  @override
  String get typeInTheHourFormat => 'समय प्रारूप टाइप करें';

  @override
  String get uninstall => 'अनइंस्टॉल करें';

  @override
  String get wallpaper => 'वॉलपेपर';

  @override
  String get wallpaperBlur => 'Blur';

  @override
  String get wallpaperBlurOff => 'Off';

  @override
  String get withEllipsisAddTo => 'इसमें जोड़ें...';

  @override
  String get timeBasedWallpaper => 'समय आधारित वॉलपेपर';

  @override
  String get pickDayWallpaper => 'दिन का वॉलपेपर चुनें';

  @override
  String get pickNightWallpaper => 'रात का वॉलपेपर चुनें';

  @override
  String get accessibility => 'पहुंच (एक्सेसिबिलिटी)';

  @override
  String get defaultLauncherIsDefault => 'LTvLauncher डिफ़ॉल्ट लॉन्चर है';

  @override
  String get defaultLauncherNotDefault => 'LTvLauncher डिफ़ॉल्ट लॉन्चर नहीं है';

  @override
  String get setAsDefaultLauncher => 'डिफ़ॉल्ट लॉन्चर के रूप में सेट करें';

  @override
  String get defaultLauncherDescription => 'डिफ़ॉल्ट लॉन्चर के रूप में सेट होने पर, होम बटन हमेशा LTvLauncher पर वापस आएगा। टीवी भी सीधे LTvLauncher में बूट होगा।';

  @override
  String get inputs => 'इनपुट';

  @override
  String get inputSources => 'इनपुट स्रोत';

  @override
  String get backupAndRestore => 'बैकअप और पुनर्स्थापना';

  @override
  String get exportBackup => 'बैकअप निर्यात करें';

  @override
  String get importBackup => 'बैकअप आयात करें';

  @override
  String exportSuccess(String path) {
    return 'बैकअप सफलतापूर्वक $path में निर्यात किया गया';
  }

  @override
  String get importSuccess => 'बैकअप सफलतापूर्वक आयात किया गया';

  @override
  String get importConfirm => 'क्या आप वाकई बैकअप आयात करना चाहते हैं? यह आपकी वर्तमान सेटिंग्स और लेआउट को ओवरराइट कर देगा।';

  @override
  String importError(String error) {
    return 'बैकअप आयात करने में विफल: $error';
  }

  @override
  String exportError(String error) {
    return 'बैकअप निर्यात करने में विफल: $error';
  }

  @override
  String get shareBackup => 'बैकअप साझा करें';

  @override
  String get shareBackupDescription => 'स्थानीय नेटवर्क पर अन्य डिवाइसों के साथ बैकअप साझा करें';

  @override
  String get stopSharing => 'साझा करना बंद करें';

  @override
  String get localNetworkSharingActive => 'स्थानीय नेटवर्क साझाकरण सक्रिय है!';

  @override
  String get localNetworkSharingInstructions => 'किसी अन्य डिवाइस को उसी Wi-Fi नेटवर्क से कनेक्ट करें और वेब ब्राउज़र में निम्न URL खोलें:';

  @override
  String get localNetworkSharingDetails => 'यहां आप अपने टीवी की सेटिंग्स/लेआउट डाउनलोड कर सकते हैं या बैकअप फ़ाइल को इस टीवी पर वापस अपलोड कर सकते हैं।';

  @override
  String failedToStartServer(String error) {
    return 'साझाकरण सर्वर प्रारंभ करने में विफल: $error';
  }

  @override
  String get notificationBell => 'सूचना घंटी';

  @override
  String get autoHideNotificationBell => 'सूचना घंटी को स्वचालित रूप से छिपाएं';

  @override
  String get continueWatching => 'देखना जारी रखें';

  @override
  String get showContinueWatchingOnHome => 'होम पर \'देखना जारी रखें\' दिखाएं';

  @override
  String get permissionDeniedContinueWatching => '\'देखना जारी रखें\' दिखाने के लिए अनुमति आवश्यक है';

  @override
  String get interface => 'इंटरफ़ेस';

  @override
  String get system => 'सिस्टम';

  @override
  String get accentColor => 'एक्सेंट रंग';

  @override
  String get miscellaneous => 'विविध';

  @override
  String get brightnessScheduler => 'चमक शेड्यूलर';

  @override
  String get screensaverSettings => 'स्क्रीनसेवर सेटिंग्स';

  @override
  String get screensaverClockStyle => 'स्क्रीनसेवर घड़ी शैली';

  @override
  String get screensaverAnimation => 'स्क्रीनसेवर एनिमेशन';

  @override
  String get screensaverAnimationBounce => 'डीवीडी बाउंस';

  @override
  String get screensaverAnimationBounceSubtitle => 'दीवार से टकराने पर रंग बदलने वाला क्लासिक डीवीडी लोगो बाउंस';

  @override
  String get screensaverAnimationFade => 'शांत फ़ेड';

  @override
  String get screensaverAnimationFadeSubtitle => 'नए स्थानों पर सहजता से फ़ेड आउट और इन';

  @override
  String get screensaverAnimationScatter => 'अक्षर बिखराव';

  @override
  String get screensaverAnimationScatterSubtitle => 'उछलते-कूदते मनोरंजक अक्षर';

  @override
  String get dataUsagePeriod => 'डेटा उपयोग अवधि';

  @override
  String get notificationAccess => 'सूचना पहुंच';

  @override
  String get notificationAccessPrompt => 'Notification access needs to be enabled in system settings. Open settings now?';

  @override
  String get granted => 'प्रदान किया गया';

  @override
  String get permissionRequired => 'अनुमति आवश्यक है';

  @override
  String get systemWidePopupAlert => 'सिस्टम-वाइड पॉपअप अलर्ट';

  @override
  String get overlayPermissionRequired => 'ओवरले अनुमति आवश्यक है';

  @override
  String get enabled => 'सक्षम';

  @override
  String get notEnabled => 'Not set';

  @override
  String get disabled => 'अक्षम';

  @override
  String get showAppNamesBelowIcons => 'आइकन के नीचे ऐप नाम दिखाएं';

  @override
  String get dataUsage => 'डेटा उपयोग';

  @override
  String get networkIndicator => 'नेटवर्क संकेतक';

  @override
  String get homeButtonFix => 'होम बटन फिक्स (Google TV)';

  @override
  String get startOnBoot => 'बूट पर शुरू करें (Google TV / Fire TV)';

  @override
  String get appLanguage => 'भाषा';

  @override
  String get systemDefault => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get english => 'अंग्रेज़ी';

  @override
  String get spanish => 'स्पेनिश';

  @override
  String get ukrainian => 'यूक्रेनियन';

  @override
  String get chinese => 'चीनी';

  @override
  String get french => 'फ्रेंच';

  @override
  String get german => 'जर्मन';

  @override
  String get japanese => 'जापानी';

  @override
  String get portuguese => 'पुर्तगाली';

  @override
  String get russian => 'रूसी';

  @override
  String get italian => 'इतालवी';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get korean => 'कोरियाई';

  @override
  String get arabic => 'अरबी';

  @override
  String get turkish => 'तुर्की';

  @override
  String get slovenian => 'स्लोवेनियाई';

  @override
  String get hebrew => 'हिब्रू';

  @override
  String get hidePersistentNotifications => 'स्थायी सूचनाएं छिपाएं';

  @override
  String get hidePersistentNotificationsDesc => 'पृष्ठभूमि सेवा और सिस्टम सूचनाएं छिपाएं';

  @override
  String get blockedNotificationApps => 'अवरुद्ध ऐप्स';

  @override
  String get blockAppNotifications => 'सूचनाएं अवरुद्ध करें';

  @override
  String get unblockAppNotifications => 'सूचनाएं अनब्लॉक करें';

  @override
  String get noBlockedApps => 'कोई अवरुद्ध ऐप नहीं';

  @override
  String get persistentNotification => 'स्थायी';

  @override
  String get unblockAll => 'सभी अनब्लॉक करें';

  @override
  String get weather => 'मौसम';

  @override
  String get showWeatherWarnings => 'मौसम और बारिश की चेतावनी दिखाएं';

  @override
  String get temperatureUnit => 'तापमान इकाई';

  @override
  String get celsius => 'सेल्सियस (°C)';

  @override
  String get fahrenheit => 'फ़ारेनहाइट (°F)';

  @override
  String get breezyWeatherSetupHint => 'मौसम और बारिश की चेतावनी देखने के लिए Breezy Weather इंस्टॉल करें और उसकी सेटिंग्स में \'स्थानीय डेटा साझाकरण\' सक्षम करें।';

  @override
  String get displayAndScreensaver => 'डिस्प्ले और स्क्रीनसेवर';

  @override
  String get notifications => 'सूचनाएं';

  @override
  String get continueWatchingDescription => 'होम स्क्रीन पर हाल ही में देखी गई फिल्में और टीवी शो दिखाएं';

  @override
  String get continueWatchingPermissionDesc => 'टीवी ऐप्स से देखने का इतिहास पढ़ने के लिए विशेष अनुमति की आवश्यकता है:';

  @override
  String get requestPermission => 'अनुमति का अनुरोध करें';

  @override
  String get dismiss => 'हटाएं';

  @override
  String get openApp => 'खोलें';

  @override
  String get notificationOptions => 'सूचना विकल्प';

  @override
  String get noBlockedAppsDesc => 'सभी ऐप्स को वर्तमान में सूचनाएं दिखाने की अनुमति है';

  @override
  String get notificationsAllowed => 'सूचनाएं चालू हैं';

  @override
  String get notificationsBlocked => 'सूचनाएं अवरुद्ध हैं';

  @override
  String get dpadDismissHint => 'बायां: हटाएं • ठीक है: विकल्प';

  @override
  String get autoAddNewApps => 'नए इंस्टॉल किए गए ऐप्स को लॉन्चर में जोड़ें';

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
