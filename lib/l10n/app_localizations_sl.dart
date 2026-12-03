import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovenian (`sl`).
class AppLocalizationsSl extends AppLocalizations {
  AppLocalizationsSl([String locale = 'sl']) : super(locale);

  @override
  String get aboutFlauncher => 'O programu LTvLauncher';

  @override
  String get addCategory => 'Dodaj kategorijo';

  @override
  String get addSection => 'Dodaj razdelek';

  @override
  String get alphabetical => 'Po abecedi';

  @override
  String get appCardHighlightAnimation => 'Animacija označevanja kartice aplikacije';

  @override
  String get appInfo => 'Podatki o aplikaciji';

  @override
  String get appKeyClick => 'Zvok klika ob pritisku tipke';

  @override
  String get applications => 'Aplikacije';

  @override
  String get autoHideAppBar => 'Samodejno skrij vrstico stanja';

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
  String get backButtonAction => 'Dejanje gumba Nazaj';

  @override
  String get category => 'Kategorija';

  @override
  String get categories => 'Kategorije';

  @override
  String get columnCount => 'Število stolpcev';

  @override
  String get date => 'Datum';

  @override
  String get dateAndTimeFormat => 'Oblika datuma in časa';

  @override
  String get delete => 'Izbriši';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Ne naredi ničesar';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'Prikaži ohranjevalnik zaslona';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Prikaži uro';

  @override
  String get dialogTextNoFileExplorer => 'Za izbiro slike namestite raziskovalec datotek.';

  @override
  String get dialogTitleBackButtonAction => 'Izberite dejanje gumba Nazaj';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Kategorija)';
  }

  @override
  String formattedDate(String dateString) {
    return 'Oblika datuma: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'Oblika časa: $timeString';
  }

  @override
  String get gradient => 'Prehod';

  @override
  String get favoriteApps => 'Priljubljene aplikacije';

  @override
  String get grid => 'Mreža';

  @override
  String get height => 'Višina';

  @override
  String get hide => 'Skrij';

  @override
  String get hiddenApplications => 'Skrite aplikacije';

  @override
  String get launcherSections => 'Razdelki';

  @override
  String get layout => 'Postavitev';

  @override
  String get loading => 'Nalaganje';

  @override
  String get manual => 'Ročno';

  @override
  String get modifySection => 'Spremeni razdelek';

  @override
  String get mustNotBeEmpty => 'Ne sme biti prazno';

  @override
  String get name => 'Ime';

  @override
  String get newSection => 'Nov razdelek';

  @override
  String get noDateFormatSpecified => 'Oblika datuma ni določena';

  @override
  String get noTimeFormatSpecified => 'Oblika časa ni določena';

  @override
  String get nonTvApplications => 'Ne-TV aplikacije';

  @override
  String get open => 'Odpri';

  @override
  String get orSelectFormatSpecifiers => 'Ali izberite določila oblike';

  @override
  String get picture => 'Slika';

  @override
  String removeFrom(String name) {
    return 'Odstrani iz $name';
  }

  @override
  String get renameCategory => 'Preimenuj kategorijo';

  @override
  String get reorder => 'Preuredi';

  @override
  String get row => 'Vrstica';

  @override
  String get rowHeight => 'Višina vrstice';

  @override
  String get save => 'Shrani';

  @override
  String get spacer => 'Presledek';

  @override
  String get spacerMaxHeightRequirement => 'Mora biti večje od 0 in manjše ali enako 500';

  @override
  String get statusBar => 'Vrstica stanja';

  @override
  String get live => 'Live';

  @override
  String get settings => 'Nastavitve';

  @override
  String get show => 'Prikaži';

  @override
  String get showCategoryTitles => 'Prikaži naslove kategorij';

  @override
  String get showCategoryAppCount => 'Prikaži število aplikacij v kategorijah';

  @override
  String get themes => 'Teme';

  @override
  String get hideHighlightOutlineOnHomescreen => 'Skrij obrobo poudarka na domačem zaslonu';

  @override
  String get appSelectorTransitionAnimation => 'Prehodna animacija izbirnika aplikacij';

  @override
  String get sort => 'Razvrsti';

  @override
  String get systemSettings => 'Sistemske nastavitve';

  @override
  String get developerOptions => 'Developer options';

  @override
  String textAboutDialog(String repoUrl) {
    return 'LTvLauncher je prilagojen odprtokodni zaganjalnik za Android TV, ki temelji na FLauncherju.\n\nRazvil LeanBitLab.\nIzvorna koda je na voljo na $repoUrl.';
  }

  @override
  String get textEmptyCategory => 'Ta kategorija je prazna.';

  @override
  String get time => 'Čas';

  @override
  String get titleStatusBarSettingsPage => 'Izberite, kaj naj bo prikazano v vrstici stanja';

  @override
  String get tvApplications => 'TV aplikacije';

  @override
  String get type => 'Vrsta';

  @override
  String get typeInTheDateFormat => 'Vnesite obliko datuma';

  @override
  String get typeInTheHourFormat => 'Vnesite obliko časa';

  @override
  String get uninstall => 'Odmesti';

  @override
  String get wallpaper => 'Ozadje';

  @override
  String get wallpaperBlur => 'Blur';

  @override
  String get wallpaperBlurOff => 'Off';

  @override
  String get withEllipsisAddTo => 'Dodaj v...';

  @override
  String get timeBasedWallpaper => 'Časovno odvisno ozadje';

  @override
  String get pickDayWallpaper => 'Izberi dnevno ozadje';

  @override
  String get pickNightWallpaper => 'Izberi nočno ozadje';

  @override
  String get accessibility => 'Dostopnost';

  @override
  String get defaultLauncherIsDefault => 'LTvLauncher je privzeti zaganjalnik';

  @override
  String get defaultLauncherNotDefault => 'LTvLauncher ni privzeti zaganjalnik';

  @override
  String get setAsDefaultLauncher => 'Nastavi kot privzeti zaganjalnik';

  @override
  String get defaultLauncherDescription => 'Ko je nastavljen kot privzeti zaganjalnik, se s pritiskom na gumb Domov vedno vrnete v LTvLauncher. TV se bo zagnal neposredno v LTvLauncher.';

  @override
  String get inputs => 'Vhodi';

  @override
  String get inputSources => 'Vhodni viri';

  @override
  String get backupAndRestore => 'Varnostno kopiranje in obnovitev';

  @override
  String get exportBackup => 'Izvozi varnostno kopijo';

  @override
  String get importBackup => 'Uvozi varnostno kopijo';

  @override
  String exportSuccess(String path) {
    return 'Varnostna kopija uspešno izvožena v $path';
  }

  @override
  String get importSuccess => 'Varnostna kopija uspešno uvožena';

  @override
  String get importConfirm => 'Ali ste prepričani, da želite uvoziti varnostno kopijo? To bo prepisalo vaše trenutne nastavitve in postavitev.';

  @override
  String importError(String error) {
    return 'Uvoz varnostne kopije ni uspel: $error';
  }

  @override
  String exportError(String error) {
    return 'Izvoz varnostne kopije ni uspel: $error';
  }

  @override
  String get shareBackup => 'Deli varnostno kopijo';

  @override
  String get shareBackupDescription => 'Deli varnostno kopijo z drugimi napravami v lokalnem omrežju';

  @override
  String get stopSharing => 'Ustavi deljenje';

  @override
  String get localNetworkSharingActive => 'Deljenje v lokalnem omrežju je aktivno!';

  @override
  String get localNetworkSharingInstructions => 'Povežite drugo napravo v isto omrežje Wi-Fi in v spletnem brskalniku odprite naslednji naslov URL:';

  @override
  String get localNetworkSharingDetails => 'Tukaj lahko prenesete nastavitve/postavitev televizorja ali naložite datoteko varnostne kopije nazaj na ta televizor.';

  @override
  String failedToStartServer(String error) {
    return 'Zagon strežnika za skupno rabo ni uspel: $error';
  }

  @override
  String get notificationBell => 'Zvonček za obvestila';

  @override
  String get autoHideNotificationBell => 'Samodejno skrij zvonček za obvestila';

  @override
  String get continueWatching => 'Nadaljuj z ogledom';

  @override
  String get showContinueWatchingOnHome => 'Prikaži Nadaljuj z ogledom na domačem zaslonu';

  @override
  String get permissionDeniedContinueWatching => 'Za prikaz Nadaljuj z ogledom je potrebno dovoljenje';

  @override
  String get interface => 'Vmesnik';

  @override
  String get system => 'Sistem';

  @override
  String get accentColor => 'Poudarjena barva';

  @override
  String get miscellaneous => 'Razno';

  @override
  String get brightnessScheduler => 'Urnik svetlosti';

  @override
  String get screensaverSettings => 'Nastavitve ohranjevalnika zaslona';

  @override
  String get screensaverClockStyle => 'Slog ure ohranjevalnika zaslona';

  @override
  String get screensaverAnimation => 'Animacija ohranjevalnika zaslona';

  @override
  String get screensaverAnimationBounce => 'DVD odboj';

  @override
  String get screensaverAnimationBounceSubtitle => 'Klasičen odboj logotipa s spreminjanjem barv ob stenah';

  @override
  String get screensaverAnimationFade => 'Minimalno bledenje';

  @override
  String get screensaverAnimationFadeSubtitle => 'Gladko bledenje in pojavljanje na novih položajih';

  @override
  String get screensaverAnimationScatter => 'Razpršeni znaki';

  @override
  String get screensaverAnimationScatterSubtitle => 'Razposajeni poskakujoči znaki';

  @override
  String get dataUsagePeriod => 'Obdobje porabe podatkov';

  @override
  String get notificationAccess => 'Dostop do obvestil';

  @override
  String get notificationAccessPrompt => 'Notification access needs to be enabled in system settings. Open settings now?';

  @override
  String get granted => 'Odobreno';

  @override
  String get permissionRequired => 'Potrebno dovoljenje';

  @override
  String get systemWidePopupAlert => 'Sistemsko pojavno opozorilo';

  @override
  String get overlayPermissionRequired => 'Potrebno dovoljenje za prekrivanje';

  @override
  String get enabled => 'Omogočeno';

  @override
  String get notEnabled => 'Not set';

  @override
  String get disabled => 'Onemogočeno';

  @override
  String get showAppNamesBelowIcons => 'Prikaži imena aplikacij pod ikonami';

  @override
  String get dataUsage => 'Poraba podatkov';

  @override
  String get networkIndicator => 'Indikator omrežja';

  @override
  String get homeButtonFix => 'Popravek gumba Domov (Google TV)';

  @override
  String get startOnBoot => 'Zaženi ob zagonu (Google TV / Fire TV)';

  @override
  String get appLanguage => 'Jezik';

  @override
  String get systemDefault => 'Sistemsko privzeto';

  @override
  String get english => 'Angleščina';

  @override
  String get spanish => 'Španščina';

  @override
  String get ukrainian => 'Ukrajinščina';

  @override
  String get chinese => 'Kitajščina';

  @override
  String get french => 'Francoščina';

  @override
  String get german => 'Nemščina';

  @override
  String get japanese => 'Japonščina';

  @override
  String get portuguese => 'Portugalščina';

  @override
  String get russian => 'Ruščina';

  @override
  String get italian => 'Italijanščina';

  @override
  String get hindi => 'Hindijščina';

  @override
  String get korean => 'Korejščina';

  @override
  String get arabic => 'Arabščina';

  @override
  String get turkish => 'Turščina';

  @override
  String get slovenian => 'Slovenščina';

  @override
  String get hebrew => 'Hebrejščina';

  @override
  String get hidePersistentNotifications => 'Skrij trajna obvestila';

  @override
  String get hidePersistentNotificationsDesc => 'Skrij obvestila trajnih storitev v ozadju in sistemska obvestila';

  @override
  String get blockedNotificationApps => 'Blokirane aplikacije';

  @override
  String get blockAppNotifications => 'Blokiraj obvestila';

  @override
  String get unblockAppNotifications => 'Odblokiraj obvestila';

  @override
  String get noBlockedApps => 'Ni blokiranih aplikacij';

  @override
  String get persistentNotification => 'Trajno';

  @override
  String get unblockAll => 'Odblokiraj vse';

  @override
  String get weather => 'Vreme';

  @override
  String get showWeatherWarnings => 'Prikaži vremenska in dežna opozorila';

  @override
  String get temperatureUnit => 'Enota za temperaturo';

  @override
  String get celsius => 'Celzij (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get breezyWeatherSetupHint => 'Namestite Breezy Weather in v njegovih nastavitvah omogočite »Lokalna skupna raba podatkov« / »Gadgetbridge«, da boste videli opozorila za vreme in dež.';

  @override
  String get displayAndScreensaver => 'Zaslon in ohranjevalnik';

  @override
  String get notifications => 'Obvestila';

  @override
  String get continueWatchingDescription => 'Prikaži nedavno gledane filme in TV-oddaje iz podprtih aplikacij na domačem zaslonu';

  @override
  String get continueWatchingPermissionDesc => 'Za branje zgodovine ogledov iz TV aplikacij je potrebno posebno dovoljenje. Odobrite ga lahko s spodnjim gumbom ali prek ADB:';

  @override
  String get requestPermission => 'Zahtevaj dovoljenje';

  @override
  String get dismiss => 'Opusti';

  @override
  String get openApp => 'Odpri';

  @override
  String get notificationOptions => 'Možnosti obvestil';

  @override
  String get noBlockedAppsDesc => 'Vsem aplikacijam je trenutno dovoljeno prikazovanje obvestil';

  @override
  String get notificationsAllowed => 'Obvestila dovoljena';

  @override
  String get notificationsBlocked => 'Obvestila blokirana';

  @override
  String get dpadDismissHint => 'Levo: Opusti • OK: Možnosti';

  @override
  String get autoAddNewApps => 'Dodaj na novo nameščene aplikacije v zaganjalnik';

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
