import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('he'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('sl'),
    Locale('tr'),
    Locale('uk'),
    Locale('zh')
  ];

  /// No description provided for @aboutFlauncher.
  ///
  /// In en, this message translates to:
  /// **'About LTvLauncher'**
  String get aboutFlauncher;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @addSection.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get addSection;

  /// No description provided for @alphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get alphabetical;

  /// No description provided for @appCardHighlightAnimation.
  ///
  /// In en, this message translates to:
  /// **'App card highlight animation'**
  String get appCardHighlightAnimation;

  /// No description provided for @appInfo.
  ///
  /// In en, this message translates to:
  /// **'Application info'**
  String get appInfo;

  /// No description provided for @appKeyClick.
  ///
  /// In en, this message translates to:
  /// **'Click sound on key press'**
  String get appKeyClick;

  /// No description provided for @applications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get applications;

  /// No description provided for @autoHideAppBar.
  ///
  /// In en, this message translates to:
  /// **'Automatically hide status bar'**
  String get autoHideAppBar;

  /// No description provided for @hotRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Hot recommendations'**
  String get hotRecommendations;

  /// No description provided for @liveButton.
  ///
  /// In en, this message translates to:
  /// **'Live button'**
  String get liveButton;

  /// No description provided for @shelltvNeedInstall.
  ///
  /// In en, this message translates to:
  /// **'Playback requires ShellTV (v2.1 or later). Download and install it now?'**
  String get shelltvNeedInstall;

  /// No description provided for @shelltvVersionLow.
  ///
  /// In en, this message translates to:
  /// **'ShellTV version too old. Please upgrade'**
  String get shelltvVersionLow;

  /// No description provided for @shelltvVersionLowMessage.
  ///
  /// In en, this message translates to:
  /// **'The installed ShellTV is older than 2.0 and cannot play properly. Download the latest version now?'**
  String get shelltvVersionLowMessage;

  /// No description provided for @shelltvFetchingUrl.
  ///
  /// In en, this message translates to:
  /// **'Fetching download link…'**
  String get shelltvFetchingUrl;

  /// No description provided for @shelltvInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing ShellTV…'**
  String get shelltvInstalling;

  /// No description provided for @shelltvDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading ShellTV…'**
  String get shelltvDownloading;

  /// No description provided for @shelltvUrlFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to get download link. Check network and retry.'**
  String get shelltvUrlFailed;

  /// No description provided for @shelltvInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Install failed. Please retry later.'**
  String get shelltvInstallFailed;

  /// No description provided for @shelltvInstallDowngradeFailed.
  ///
  /// In en, this message translates to:
  /// **'A newer ShellTV is already installed. No reinstall needed.'**
  String get shelltvInstallDowngradeFailed;

  /// No description provided for @shelltvDisabled.
  ///
  /// In en, this message translates to:
  /// **'ShellTV is disabled'**
  String get shelltvDisabled;

  /// No description provided for @shelltvDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'ShellTV is disabled. Enable it in app settings to continue watching.'**
  String get shelltvDisabledMessage;

  /// No description provided for @shelltvNeedInstallPermission.
  ///
  /// In en, this message translates to:
  /// **'Unknown-sources permission is off, so ShellTV cannot be installed. Open settings to allow it, then the download continues automatically.'**
  String get shelltvNeedInstallPermission;

  /// No description provided for @shelltvWaitingPermission.
  ///
  /// In en, this message translates to:
  /// **'Waiting for permission…'**
  String get shelltvWaitingPermission;

  /// No description provided for @backButtonAction.
  ///
  /// In en, this message translates to:
  /// **'Back button action'**
  String get backButtonAction;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @columnCount.
  ///
  /// In en, this message translates to:
  /// **'Column count'**
  String get columnCount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @dateAndTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Date and time format'**
  String get dateAndTimeFormat;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @dialogOptionBackButtonActionDoNothing.
  ///
  /// In en, this message translates to:
  /// **'Do nothing'**
  String get dialogOptionBackButtonActionDoNothing;

  /// No description provided for @dialogOptionBackButtonActionShowScreensaver.
  ///
  /// In en, this message translates to:
  /// **'Show screensaver'**
  String get dialogOptionBackButtonActionShowScreensaver;

  /// No description provided for @dialogOptionBackButtonActionShowClock.
  ///
  /// In en, this message translates to:
  /// **'Show clock'**
  String get dialogOptionBackButtonActionShowClock;

  /// No description provided for @dialogTextNoFileExplorer.
  ///
  /// In en, this message translates to:
  /// **'Please install a file explorer in order to pick a picture.'**
  String get dialogTextNoFileExplorer;

  /// No description provided for @dialogTitleBackButtonAction.
  ///
  /// In en, this message translates to:
  /// **'Choose the back button action'**
  String get dialogTitleBackButtonAction;

  /// No description provided for @disambiguateCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} (Category)'**
  String disambiguateCategoryTitle(String title);

  /// No description provided for @formattedDate.
  ///
  /// In en, this message translates to:
  /// **'Formatted date: {dateString}'**
  String formattedDate(String dateString);

  /// No description provided for @formattedTime.
  ///
  /// In en, this message translates to:
  /// **'Formatted time: {timeString}'**
  String formattedTime(String timeString);

  /// No description provided for @gradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get gradient;

  /// No description provided for @favoriteApps.
  ///
  /// In en, this message translates to:
  /// **'Favorite Apps'**
  String get favoriteApps;

  /// No description provided for @grid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get grid;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @hiddenApplications.
  ///
  /// In en, this message translates to:
  /// **'Hidden Apps'**
  String get hiddenApplications;

  /// No description provided for @launcherSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get launcherSections;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @modifySection.
  ///
  /// In en, this message translates to:
  /// **'Modify section'**
  String get modifySection;

  /// No description provided for @mustNotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Must not be empty'**
  String get mustNotBeEmpty;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @newSection.
  ///
  /// In en, this message translates to:
  /// **'New section'**
  String get newSection;

  /// No description provided for @noDateFormatSpecified.
  ///
  /// In en, this message translates to:
  /// **'No date format specified'**
  String get noDateFormatSpecified;

  /// No description provided for @noTimeFormatSpecified.
  ///
  /// In en, this message translates to:
  /// **'No time format specified'**
  String get noTimeFormatSpecified;

  /// No description provided for @nonTvApplications.
  ///
  /// In en, this message translates to:
  /// **'Non-TV Apps'**
  String get nonTvApplications;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @orSelectFormatSpecifiers.
  ///
  /// In en, this message translates to:
  /// **'Or select format specifiers'**
  String get orSelectFormatSpecifiers;

  /// No description provided for @picture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get picture;

  /// No description provided for @removeFrom.
  ///
  /// In en, this message translates to:
  /// **'Remove from {name}'**
  String removeFrom(String name);

  /// No description provided for @renameCategory.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get renameCategory;

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @row.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get row;

  /// No description provided for @rowHeight.
  ///
  /// In en, this message translates to:
  /// **'Row height'**
  String get rowHeight;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @spacer.
  ///
  /// In en, this message translates to:
  /// **'Spacer'**
  String get spacer;

  /// No description provided for @spacerMaxHeightRequirement.
  ///
  /// In en, this message translates to:
  /// **'Must be greater than 0 and less than or equal to 500'**
  String get spacerMaxHeightRequirement;

  /// No description provided for @statusBar.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get statusBar;

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @showCategoryTitles.
  ///
  /// In en, this message translates to:
  /// **'Show category titles'**
  String get showCategoryTitles;

  /// No description provided for @showCategoryAppCount.
  ///
  /// In en, this message translates to:
  /// **'Show app count in categories'**
  String get showCategoryAppCount;

  /// No description provided for @themes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themes;

  /// No description provided for @hideHighlightOutlineOnHomescreen.
  ///
  /// In en, this message translates to:
  /// **'Hide highlight outline on homescreen'**
  String get hideHighlightOutlineOnHomescreen;

  /// No description provided for @appSelectorTransitionAnimation.
  ///
  /// In en, this message translates to:
  /// **'App selector transition animation'**
  String get appSelectorTransitionAnimation;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @systemSettings.
  ///
  /// In en, this message translates to:
  /// **'More settings'**
  String get systemSettings;

  /// No description provided for @developerOptions.
  ///
  /// In en, this message translates to:
  /// **'Developer options'**
  String get developerOptions;

  /// No description provided for @textAboutDialog.
  ///
  /// In en, this message translates to:
  /// **'LTvLauncher is a customized open-source launcher for Android TV, based on FLauncher.\n\nDeveloped by LeanBitLab.\nSource code available at {repoUrl}.'**
  String textAboutDialog(String repoUrl);

  /// No description provided for @textEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'This category is empty.'**
  String get textEmptyCategory;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @titleStatusBarSettingsPage.
  ///
  /// In en, this message translates to:
  /// **'Choose what to display in the status bar'**
  String get titleStatusBarSettingsPage;

  /// No description provided for @tvApplications.
  ///
  /// In en, this message translates to:
  /// **'TV Apps'**
  String get tvApplications;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @typeInTheDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Type in the date format'**
  String get typeInTheDateFormat;

  /// No description provided for @typeInTheHourFormat.
  ///
  /// In en, this message translates to:
  /// **'Type in the hour format'**
  String get typeInTheHourFormat;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @wallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get wallpaper;

  /// No description provided for @wallpaperBlur.
  ///
  /// In en, this message translates to:
  /// **'Blur'**
  String get wallpaperBlur;

  /// No description provided for @wallpaperBlurOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get wallpaperBlurOff;

  /// No description provided for @withEllipsisAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to...'**
  String get withEllipsisAddTo;

  /// No description provided for @timeBasedWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Time based wallpaper'**
  String get timeBasedWallpaper;

  /// No description provided for @pickDayWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Pick day wallpaper'**
  String get pickDayWallpaper;

  /// No description provided for @pickNightWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Pick night wallpaper'**
  String get pickNightWallpaper;

  /// No description provided for @accessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibility;

  /// No description provided for @defaultLauncherIsDefault.
  ///
  /// In en, this message translates to:
  /// **'LTvLauncher is the default launcher'**
  String get defaultLauncherIsDefault;

  /// No description provided for @defaultLauncherNotDefault.
  ///
  /// In en, this message translates to:
  /// **'LTvLauncher is not the default launcher'**
  String get defaultLauncherNotDefault;

  /// No description provided for @setAsDefaultLauncher.
  ///
  /// In en, this message translates to:
  /// **'Set as default launcher'**
  String get setAsDefaultLauncher;

  /// No description provided for @defaultLauncherDescription.
  ///
  /// In en, this message translates to:
  /// **'When set as the default launcher, the Home button will always return to LTvLauncher. The TV will also boot directly into LTvLauncher.'**
  String get defaultLauncherDescription;

  /// No description provided for @inputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get inputs;

  /// No description provided for @inputSources.
  ///
  /// In en, this message translates to:
  /// **'Input Sources'**
  String get inputSources;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupAndRestore;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get importBackup;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully to {path}'**
  String exportSuccess(String path);

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup imported successfully'**
  String get importSuccess;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to import the backup? This will overwrite your current settings and layout.'**
  String get importConfirm;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Failed to import backup: {error}'**
  String importError(String error);

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Failed to export backup: {error}'**
  String exportError(String error);

  /// No description provided for @shareBackup.
  ///
  /// In en, this message translates to:
  /// **'Share Backup'**
  String get shareBackup;

  /// No description provided for @shareBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Share backup with other devices on local network'**
  String get shareBackupDescription;

  /// No description provided for @stopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop Sharing'**
  String get stopSharing;

  /// No description provided for @localNetworkSharingActive.
  ///
  /// In en, this message translates to:
  /// **'Local network sharing is active!'**
  String get localNetworkSharingActive;

  /// No description provided for @localNetworkSharingInstructions.
  ///
  /// In en, this message translates to:
  /// **'Connect another device to the same Wi-Fi network and open the following URL in a web browser:'**
  String get localNetworkSharingInstructions;

  /// No description provided for @localNetworkSharingDetails.
  ///
  /// In en, this message translates to:
  /// **'Here you can download your TV settings/layout or upload a backup file back to this TV.'**
  String get localNetworkSharingDetails;

  /// No description provided for @failedToStartServer.
  ///
  /// In en, this message translates to:
  /// **'Failed to start sharing server: {error}'**
  String failedToStartServer(String error);

  /// No description provided for @notificationBell.
  ///
  /// In en, this message translates to:
  /// **'Notification Bell'**
  String get notificationBell;

  /// No description provided for @autoHideNotificationBell.
  ///
  /// In en, this message translates to:
  /// **'Auto-hide Notification Bell'**
  String get autoHideNotificationBell;

  /// No description provided for @continueWatching.
  ///
  /// In en, this message translates to:
  /// **'Continue Watching'**
  String get continueWatching;

  /// No description provided for @showContinueWatchingOnHome.
  ///
  /// In en, this message translates to:
  /// **'Show Continue Watching on Home'**
  String get showContinueWatchingOnHome;

  /// No description provided for @permissionDeniedContinueWatching.
  ///
  /// In en, this message translates to:
  /// **'Permission required to show Continue Watching'**
  String get permissionDeniedContinueWatching;

  /// No description provided for @interface.
  ///
  /// In en, this message translates to:
  /// **'Interface'**
  String get interface;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get accentColor;

  /// No description provided for @miscellaneous.
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get miscellaneous;

  /// No description provided for @brightnessScheduler.
  ///
  /// In en, this message translates to:
  /// **'Brightness Scheduler'**
  String get brightnessScheduler;

  /// No description provided for @screensaverSettings.
  ///
  /// In en, this message translates to:
  /// **'Screensaver Settings'**
  String get screensaverSettings;

  /// No description provided for @screensaverClockStyle.
  ///
  /// In en, this message translates to:
  /// **'Screensaver Clock Style'**
  String get screensaverClockStyle;

  /// No description provided for @screensaverAnimation.
  ///
  /// In en, this message translates to:
  /// **'Screensaver Animation'**
  String get screensaverAnimation;

  /// No description provided for @screensaverAnimationBounce.
  ///
  /// In en, this message translates to:
  /// **'DVD Bounce'**
  String get screensaverAnimationBounce;

  /// No description provided for @screensaverAnimationBounceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classic floating DVD logo bounce with wall color shifts'**
  String get screensaverAnimationBounceSubtitle;

  /// No description provided for @screensaverAnimationFade.
  ///
  /// In en, this message translates to:
  /// **'Minimal Fade'**
  String get screensaverAnimationFade;

  /// No description provided for @screensaverAnimationFadeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Smooth fade out and in at new positions'**
  String get screensaverAnimationFadeSubtitle;

  /// No description provided for @screensaverAnimationScatter.
  ///
  /// In en, this message translates to:
  /// **'Character Scatter'**
  String get screensaverAnimationScatter;

  /// No description provided for @screensaverAnimationScatterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Playful bouncing characters'**
  String get screensaverAnimationScatterSubtitle;

  /// No description provided for @dataUsagePeriod.
  ///
  /// In en, this message translates to:
  /// **'Data Usage Period'**
  String get dataUsagePeriod;

  /// No description provided for @notificationAccess.
  ///
  /// In en, this message translates to:
  /// **'Notification Access'**
  String get notificationAccess;

  /// No description provided for @notificationAccessPrompt.
  ///
  /// In en, this message translates to:
  /// **'Notification access needs to be enabled in system settings. Open settings now?'**
  String get notificationAccessPrompt;

  /// No description provided for @granted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get granted;

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequired;

  /// No description provided for @systemWidePopupAlert.
  ///
  /// In en, this message translates to:
  /// **'System-wide Popup Alert'**
  String get systemWidePopupAlert;

  /// No description provided for @overlayPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Overlay Permission Required'**
  String get overlayPermissionRequired;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @notEnabled.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notEnabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @showAppNamesBelowIcons.
  ///
  /// In en, this message translates to:
  /// **'Show App Names Below Icons'**
  String get showAppNamesBelowIcons;

  /// No description provided for @dataUsage.
  ///
  /// In en, this message translates to:
  /// **'Data Usage'**
  String get dataUsage;

  /// No description provided for @networkIndicator.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get networkIndicator;

  /// No description provided for @homeButtonFix.
  ///
  /// In en, this message translates to:
  /// **'Home Button Fix (Google TV)'**
  String get homeButtonFix;

  /// No description provided for @startOnBoot.
  ///
  /// In en, this message translates to:
  /// **'Start on boot (Google TV / Fire TV)'**
  String get startOnBoot;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get appLanguage;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @ukrainian.
  ///
  /// In en, this message translates to:
  /// **'Ukrainian'**
  String get ukrainian;

  /// No description provided for @chinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get chinese;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// No description provided for @japanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get japanese;

  /// No description provided for @portuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get portuguese;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russian;

  /// No description provided for @italian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get italian;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @korean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get korean;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @turkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get turkish;

  /// No description provided for @slovenian.
  ///
  /// In en, this message translates to:
  /// **'Slovenian'**
  String get slovenian;

  /// No description provided for @hebrew.
  ///
  /// In en, this message translates to:
  /// **'Hebrew'**
  String get hebrew;

  /// No description provided for @hidePersistentNotifications.
  ///
  /// In en, this message translates to:
  /// **'Hide Persistent Notifications'**
  String get hidePersistentNotifications;

  /// No description provided for @hidePersistentNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide ongoing background service and system notifications'**
  String get hidePersistentNotificationsDesc;

  /// No description provided for @blockedNotificationApps.
  ///
  /// In en, this message translates to:
  /// **'Blocked Apps'**
  String get blockedNotificationApps;

  /// No description provided for @blockAppNotifications.
  ///
  /// In en, this message translates to:
  /// **'Block Notifications'**
  String get blockAppNotifications;

  /// No description provided for @unblockAppNotifications.
  ///
  /// In en, this message translates to:
  /// **'Unblock Notifications'**
  String get unblockAppNotifications;

  /// No description provided for @noBlockedApps.
  ///
  /// In en, this message translates to:
  /// **'No blocked apps'**
  String get noBlockedApps;

  /// No description provided for @persistentNotification.
  ///
  /// In en, this message translates to:
  /// **'Persistent'**
  String get persistentNotification;

  /// No description provided for @unblockAll.
  ///
  /// In en, this message translates to:
  /// **'Unblock All'**
  String get unblockAll;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @showWeatherWarnings.
  ///
  /// In en, this message translates to:
  /// **'Show Weather & Rain Warnings'**
  String get showWeatherWarnings;

  /// No description provided for @temperatureUnit.
  ///
  /// In en, this message translates to:
  /// **'Temperature Unit'**
  String get temperatureUnit;

  /// No description provided for @celsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius (°C)'**
  String get celsius;

  /// No description provided for @fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit (°F)'**
  String get fahrenheit;

  /// No description provided for @breezyWeatherSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Install Breezy Weather and enable \'Local data sharing\' / \'Gadgetbridge\' in its settings to see weather and rain warnings.'**
  String get breezyWeatherSetupHint;

  /// No description provided for @displayAndScreensaver.
  ///
  /// In en, this message translates to:
  /// **'Display & Screensaver'**
  String get displayAndScreensaver;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @continueWatchingDescription.
  ///
  /// In en, this message translates to:
  /// **'Show recently watched movies and TV shows from supported apps on your home screen'**
  String get continueWatchingDescription;

  /// No description provided for @continueWatchingPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Special permission is required to read watch history from TV apps. You can grant it using the button below or via ADB:'**
  String get continueWatchingPermissionDesc;

  /// No description provided for @requestPermission.
  ///
  /// In en, this message translates to:
  /// **'Request Permission'**
  String get requestPermission;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @openApp.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openApp;

  /// No description provided for @notificationOptions.
  ///
  /// In en, this message translates to:
  /// **'Notification Options'**
  String get notificationOptions;

  /// No description provided for @noBlockedAppsDesc.
  ///
  /// In en, this message translates to:
  /// **'All applications are currently allowed to show notifications'**
  String get noBlockedAppsDesc;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications Allowed'**
  String get notificationsAllowed;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications Blocked'**
  String get notificationsBlocked;

  /// No description provided for @dpadDismissHint.
  ///
  /// In en, this message translates to:
  /// **'Left: Dismiss • OK: Options'**
  String get dpadDismissHint;

  /// No description provided for @autoAddNewApps.
  ///
  /// In en, this message translates to:
  /// **'Add newly installed apps to launcher'**
  String get autoAddNewApps;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @accessibilityPermission.
  ///
  /// In en, this message translates to:
  /// **'Accessibility Permission'**
  String get accessibilityPermission;

  /// No description provided for @addToCategory.
  ///
  /// In en, this message translates to:
  /// **'Add to Category'**
  String get addToCategory;

  /// No description provided for @allHiddenProgramsRestored.
  ///
  /// In en, this message translates to:
  /// **'All hidden programs restored'**
  String get allHiddenProgramsRestored;

  /// No description provided for @appsWithContinueWatching.
  ///
  /// In en, this message translates to:
  /// **'Apps with Continue Watching'**
  String get appsWithContinueWatching;

  /// No description provided for @cardSize.
  ///
  /// In en, this message translates to:
  /// **'Card Size'**
  String get cardSize;

  /// No description provided for @clearCustomBanner.
  ///
  /// In en, this message translates to:
  /// **'Clear Custom Banner'**
  String get clearCustomBanner;

  /// No description provided for @customName.
  ///
  /// In en, this message translates to:
  /// **'Custom Name'**
  String get customName;

  /// No description provided for @customNameEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Custom...'**
  String get customNameEllipsis;

  /// No description provided for @selectName.
  ///
  /// In en, this message translates to:
  /// **'Select a name'**
  String get selectName;

  /// No description provided for @sectionFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get sectionFavorites;

  /// No description provided for @sectionMoviesShows.
  ///
  /// In en, this message translates to:
  /// **'Movies & Shows'**
  String get sectionMoviesShows;

  /// No description provided for @sectionMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get sectionMusic;

  /// No description provided for @sectionGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get sectionGames;

  /// No description provided for @sectionEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get sectionEntertainment;

  /// No description provided for @sectionLiveTv.
  ///
  /// In en, this message translates to:
  /// **'Live TV'**
  String get sectionLiveTv;

  /// No description provided for @sectionSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get sectionSports;

  /// No description provided for @sectionNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get sectionNews;

  /// No description provided for @sectionTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get sectionTools;

  /// No description provided for @episodeVideoDetails.
  ///
  /// In en, this message translates to:
  /// **'Episode & Video Details'**
  String get episodeVideoDetails;

  /// No description provided for @failedToClearBanner.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear banner: {error}'**
  String failedToClearBanner(String error);

  /// No description provided for @failedToSetBanner.
  ///
  /// In en, this message translates to:
  /// **'Failed to set banner: {error}'**
  String failedToSetBanner(String error);

  /// No description provided for @hideNearlyFinished.
  ///
  /// In en, this message translates to:
  /// **'Hide Nearly Finished'**
  String get hideNearlyFinished;

  /// No description provided for @lastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last Used'**
  String get lastUsed;

  /// No description provided for @maximumItems.
  ///
  /// In en, this message translates to:
  /// **'Maximum Items'**
  String get maximumItems;

  /// No description provided for @notificationAccessAdb.
  ///
  /// In en, this message translates to:
  /// **'Notification Access (ADB Required)'**
  String get notificationAccessAdb;

  /// No description provided for @openAppInfo.
  ///
  /// In en, this message translates to:
  /// **'Open App Info'**
  String get openAppInfo;

  /// No description provided for @overlayPermission.
  ///
  /// In en, this message translates to:
  /// **'Overlay Permission'**
  String get overlayPermission;

  /// No description provided for @playResume.
  ///
  /// In en, this message translates to:
  /// **'Play / Resume'**
  String get playResume;

  /// No description provided for @playbackPercentage.
  ///
  /// In en, this message translates to:
  /// **'Playback Percentage'**
  String get playbackPercentage;

  /// No description provided for @playbackProgressBar.
  ///
  /// In en, this message translates to:
  /// **'Playback Progress Bar'**
  String get playbackProgressBar;

  /// No description provided for @setCustomBanner.
  ///
  /// In en, this message translates to:
  /// **'Set Custom Banner'**
  String get setCustomBanner;

  /// No description provided for @watchNextAccessAdb.
  ///
  /// In en, this message translates to:
  /// **'Watch Next Access (ADB Required)'**
  String get watchNextAccessAdb;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export Failed'**
  String get exportFailed;

  /// No description provided for @exportSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Success'**
  String get exportSuccessTitle;

  /// No description provided for @importLabel.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importLabel;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import Failed'**
  String get importFailed;

  /// No description provided for @importSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Success'**
  String get importSuccessTitle;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Share Failed'**
  String get shareFailed;

  /// No description provided for @noBackupFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No backup files found.'**
  String get noBackupFilesFound;

  /// No description provided for @failedToShareBackup.
  ///
  /// In en, this message translates to:
  /// **'Failed to share backup: {error}'**
  String failedToShareBackup(String error);

  /// No description provided for @supportAndDonate.
  ///
  /// In en, this message translates to:
  /// **'Support & Donate'**
  String get supportAndDonate;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to Fav'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from Fav'**
  String get removeFromFavorites;

  /// No description provided for @autoUpdateWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Auto-update wallpaper'**
  String get autoUpdateWallpaper;

  /// No description provided for @wallpaperUpdateInterval.
  ///
  /// In en, this message translates to:
  /// **'Update interval'**
  String get wallpaperUpdateInterval;

  /// No description provided for @intervalMinute.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get intervalMinute;

  /// No description provided for @intervalNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get intervalNever;

  /// No description provided for @intervalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes'**
  String intervalMinutes(int count);

  /// No description provided for @reorderSectionsHint.
  ///
  /// In en, this message translates to:
  /// **'Press ◄ / ► then use ▲ / ▼ to reorder. Sections above the divider are pinned and cannot move; below it they cannot cross the divider'**
  String get reorderSectionsHint;

  /// No description provided for @notificationAccessInstructions.
  ///
  /// In en, this message translates to:
  /// **'Android TV does not provide a system settings screen for \"Notification Access\" (listening to notifications from other apps).\n\nNote: Enabling \"Show notifications\" in TV App Settings only controls outgoing notifications from this app, not Notification Access.\n\nTo grant Notification Access, connect your TV via ADB and run:'**
  String get notificationAccessInstructions;

  /// No description provided for @overlayPermissionInstructions.
  ///
  /// In en, this message translates to:
  /// **'On this device, the Overlay Permission settings screen could not be opened automatically.\n\nTo enable overlay popups, grant permission manually via ADB from a computer connected to the TV:'**
  String get overlayPermissionInstructions;

  /// No description provided for @wallpaperSource.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper source'**
  String get wallpaperSource;

  /// No description provided for @wallpaperSourceUrl.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get wallpaperSourceUrl;

  /// No description provided for @wallpaperSourceFolder.
  ///
  /// In en, this message translates to:
  /// **'Local folder'**
  String get wallpaperSourceFolder;

  /// No description provided for @wallpaperUrl.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper URL'**
  String get wallpaperUrl;

  /// No description provided for @wallpaperFolderPath.
  ///
  /// In en, this message translates to:
  /// **'Folder path'**
  String get wallpaperFolderPath;

  /// No description provided for @wallpaperFolderImages.
  ///
  /// In en, this message translates to:
  /// **'{count} images'**
  String wallpaperFolderImages(int count);

  /// No description provided for @wallpaperFolderInvalid.
  ///
  /// In en, this message translates to:
  /// **'Folder not found or contains no images'**
  String get wallpaperFolderInvalid;

  /// No description provided for @browseFolders.
  ///
  /// In en, this message translates to:
  /// **'Browse folders'**
  String get browseFolders;

  /// No description provided for @selectThisFolder.
  ///
  /// In en, this message translates to:
  /// **'Use this folder'**
  String get selectThisFolder;

  /// No description provided for @parentFolder.
  ///
  /// In en, this message translates to:
  /// **'Parent folder'**
  String get parentFolder;

  /// No description provided for @wallpaperChannelHome.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper (home page)'**
  String get wallpaperChannelHome;

  /// No description provided for @wallpaperChannelApps.
  ///
  /// In en, this message translates to:
  /// **'Background (apps page)'**
  String get wallpaperChannelApps;

  /// No description provided for @wallpaperChannelScreensaver.
  ///
  /// In en, this message translates to:
  /// **'Screensaver'**
  String get wallpaperChannelScreensaver;

  /// No description provided for @wallpaperSourceBuiltin.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get wallpaperSourceBuiltin;

  /// No description provided for @wallpaperSourceNone.
  ///
  /// In en, this message translates to:
  /// **'None (tone only)'**
  String get wallpaperSourceNone;

  /// No description provided for @manualSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Pick an image'**
  String get manualSelectImage;

  /// No description provided for @nextImage.
  ///
  /// In en, this message translates to:
  /// **'Next image'**
  String get nextImage;

  /// No description provided for @autoUpdateBackground.
  ///
  /// In en, this message translates to:
  /// **'Auto-switch background'**
  String get autoUpdateBackground;

  /// No description provided for @backgroundUpdateInterval.
  ///
  /// In en, this message translates to:
  /// **'Switch interval'**
  String get backgroundUpdateInterval;

  /// No description provided for @screensaverUpdateInterval.
  ///
  /// In en, this message translates to:
  /// **'Image switch interval'**
  String get screensaverUpdateInterval;

  /// No description provided for @imageUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'No image applied (check the source)'**
  String get imageUpdateFailed;

  /// No description provided for @imageApplied.
  ///
  /// In en, this message translates to:
  /// **'Image updated'**
  String get imageApplied;

  /// No description provided for @screensaverNote.
  ///
  /// In en, this message translates to:
  /// **'The screensaver always rotates images automatically.'**
  String get screensaverNote;

  /// No description provided for @wallpaperUrlEditingHint.
  ///
  /// In en, this message translates to:
  /// **'OK to edit, BACK to finish'**
  String get wallpaperUrlEditingHint;

  /// No description provided for @wallpaperUrlHint.
  ///
  /// In en, this message translates to:
  /// **'http://... or https://...'**
  String get wallpaperUrlHint;

  /// No description provided for @wallpaperHomeSection.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get wallpaperHomeSection;

  /// No description provided for @wallpaperAppsSection.
  ///
  /// In en, this message translates to:
  /// **'Apps page'**
  String get wallpaperAppsSection;

  /// No description provided for @installTitle.
  ///
  /// In en, this message translates to:
  /// **'Install app'**
  String get installTitle;

  /// No description provided for @installStorageAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Storage access permission is required to browse files'**
  String get installStorageAccessRequired;

  /// No description provided for @installGrantAccess.
  ///
  /// In en, this message translates to:
  /// **'Grant access'**
  String get installGrantAccess;

  /// No description provided for @installLocal.
  ///
  /// In en, this message translates to:
  /// **'Install from storage'**
  String get installLocal;

  /// No description provided for @installLocalDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse APK files on this device'**
  String get installLocalDesc;

  /// No description provided for @installPush.
  ///
  /// In en, this message translates to:
  /// **'LAN push'**
  String get installPush;

  /// No description provided for @installPushDesc.
  ///
  /// In en, this message translates to:
  /// **'Upload an APK from a computer browser'**
  String get installPushDesc;

  /// No description provided for @unknownSourcesWarning.
  ///
  /// In en, this message translates to:
  /// **'Unknown sources off'**
  String get unknownSourcesWarning;

  /// No description provided for @openSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettingsAction;

  /// No description provided for @parentDirectory.
  ///
  /// In en, this message translates to:
  /// **'Parent directory'**
  String get parentDirectory;

  /// No description provided for @emptyDirectory.
  ///
  /// In en, this message translates to:
  /// **'No APK files in this directory'**
  String get emptyDirectory;

  /// No description provided for @apkInfoSection.
  ///
  /// In en, this message translates to:
  /// **'App info'**
  String get apkInfoSection;

  /// No description provided for @apkLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get apkLabel;

  /// No description provided for @iconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconLabel;

  /// No description provided for @packageNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Package name'**
  String get packageNameLabel;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @versionNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Version number'**
  String get versionNumberLabel;

  /// No description provided for @versionNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Version name'**
  String get versionNameLabel;

  /// No description provided for @versionCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Version code'**
  String get versionCodeLabel;

  /// No description provided for @sizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizeLabel;

  /// No description provided for @sdkLabel.
  ///
  /// In en, this message translates to:
  /// **'SDK (target/min)'**
  String get sdkLabel;

  /// No description provided for @noPermissions.
  ///
  /// In en, this message translates to:
  /// **'No permissions declared'**
  String get noPermissions;

  /// No description provided for @installAction.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get installAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @installingTitle.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get installingTitle;

  /// No description provided for @installWaitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Waiting for system confirmation…'**
  String get installWaitConfirm;

  /// No description provided for @installSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Installation complete'**
  String get installSuccessTitle;

  /// No description provided for @installFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Installation failed'**
  String get installFailedTitle;

  /// No description provided for @installHandoffTitle.
  ///
  /// In en, this message translates to:
  /// **'Handed off to system installer'**
  String get installHandoffTitle;

  /// No description provided for @installHandoffMessage.
  ///
  /// In en, this message translates to:
  /// **'Please finish the installation in the system installer screen.'**
  String get installHandoffMessage;

  /// No description provided for @installHandoffFailed.
  ///
  /// In en, this message translates to:
  /// **'System installer is unavailable.'**
  String get installHandoffFailed;

  /// No description provided for @failureBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked by system policy'**
  String get failureBlocked;

  /// No description provided for @failureAborted.
  ///
  /// In en, this message translates to:
  /// **'Installation cancelled'**
  String get failureAborted;

  /// No description provided for @failureConflict.
  ///
  /// In en, this message translates to:
  /// **'Signature or version conflict — uninstall the old version first'**
  String get failureConflict;

  /// No description provided for @failureIncompatible.
  ///
  /// In en, this message translates to:
  /// **'App incompatible with this device'**
  String get failureIncompatible;

  /// No description provided for @failureInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid or corrupted APK'**
  String get failureInvalid;

  /// No description provided for @failureStorage.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage space'**
  String get failureStorage;

  /// No description provided for @failureGeneric.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get failureGeneric;

  /// No description provided for @pushUrlTitle.
  ///
  /// In en, this message translates to:
  /// **'Open this address in your computer\'s browser'**
  String get pushUrlTitle;

  /// No description provided for @pushWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for upload — keep this page open'**
  String get pushWaiting;

  /// No description provided for @pushReceiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get pushReceiving;

  /// No description provided for @pushFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Server failed to start'**
  String get pushFailedTitle;

  /// No description provided for @pushHintSameLan.
  ///
  /// In en, this message translates to:
  /// **'Your computer must be on the same network as the box'**
  String get pushHintSameLan;

  /// No description provided for @readApkFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read APK info'**
  String get readApkFailed;

  /// No description provided for @installTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out waiting for result — check the system dialog on TV'**
  String get installTimeout;

  /// No description provided for @doneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneAction;

  /// No description provided for @permissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Permissions ({count})'**
  String permissionsLabel(int count);

  /// No description provided for @installSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Installed: {packageName}'**
  String installSuccessBody(String packageName);

  /// No description provided for @systemApps.
  ///
  /// In en, this message translates to:
  /// **'System Apps'**
  String get systemApps;

  /// No description provided for @systemAppsDesc.
  ///
  /// In en, this message translates to:
  /// **'Server recommended'**
  String get systemAppsDesc;

  /// No description provided for @downloadFailedHttp.
  ///
  /// In en, this message translates to:
  /// **'Download failed (HTTP {code})'**
  String downloadFailedHttp(String code);

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String downloadFailed(String error);

  /// No description provided for @downloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}  {received}{total}'**
  String downloadingProgress(String name, String received, String total);

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Load failed: {error}'**
  String loadFailed(String error);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @lanPush.
  ///
  /// In en, this message translates to:
  /// **'LAN Push'**
  String get lanPush;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get restoreBackup;

  /// No description provided for @restoreOverwriteWarning.
  ///
  /// In en, this message translates to:
  /// **'Current settings will be overwritten'**
  String get restoreOverwriteWarning;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String restoreFailed(String error);

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @saveConfig.
  ///
  /// In en, this message translates to:
  /// **'Save Config'**
  String get saveConfig;

  /// No description provided for @configBackupManager.
  ///
  /// In en, this message translates to:
  /// **'Config Backup Manager'**
  String get configBackupManager;

  /// No description provided for @uploadApkOrBackup.
  ///
  /// In en, this message translates to:
  /// **'Upload APK or backup'**
  String get uploadApkOrBackup;

  /// No description provided for @storagePermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Storage Permission Required'**
  String get storagePermissionRequired;

  /// No description provided for @storagePermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Saving backups to Internal Storage/Download requires storage read/write permission.\n\nOnce granted, backups survive app uninstall.'**
  String get storagePermissionDesc;

  /// No description provided for @exportToPrivateDir.
  ///
  /// In en, this message translates to:
  /// **'Export to private dir'**
  String get exportToPrivateDir;

  /// No description provided for @grantAccess.
  ///
  /// In en, this message translates to:
  /// **'Grant'**
  String get grantAccess;

  /// No description provided for @privateDirWarning.
  ///
  /// In en, this message translates to:
  /// **'{path}\n\nNote: this is the app\'s private directory; backups are deleted when the app is uninstalled.'**
  String privateDirWarning(String path);

  /// No description provided for @loadBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load backups: {error}'**
  String loadBackupFailed(String error);

  /// No description provided for @noBackupFiles.
  ///
  /// In en, this message translates to:
  /// **'No backup files'**
  String get noBackupFiles;

  /// No description provided for @phoneDownloadUrl.
  ///
  /// In en, this message translates to:
  /// **'Download on phone: {url}/backups (same WiFi as the box)'**
  String phoneDownloadUrl(String url);

  /// No description provided for @phoneDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Phone download server failed (port busy). Retry via Install → Push.'**
  String get phoneDownloadFailed;

  /// No description provided for @phoneDownloadStarting.
  ///
  /// In en, this message translates to:
  /// **'Phone download server starting…'**
  String get phoneDownloadStarting;

  /// No description provided for @storageAccessWarning.
  ///
  /// In en, this message translates to:
  /// **'Missing \"All files access\" permission; cannot read backups in internal storage'**
  String get storageAccessWarning;

  /// No description provided for @confirmRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore \"{name}\"?\nCurrent settings will be overwritten.'**
  String confirmRestore(String name);

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restore successful'**
  String get restoreSuccess;

  /// No description provided for @restoreSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Settings restored from backup.'**
  String get restoreSuccessBody;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?\nThis cannot be undone.'**
  String confirmDelete(String name);

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @deleteBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Backup'**
  String get deleteBackupTitle;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get deleteFailed;

  /// No description provided for @deleteFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete this file. Check storage permission.'**
  String get deleteFailedBody;

  /// No description provided for @internalStorage.
  ///
  /// In en, this message translates to:
  /// **'Internal Storage'**
  String get internalStorage;

  /// No description provided for @failedToLoadBackups.
  ///
  /// In en, this message translates to:
  /// **'Failed to load backups: {error}'**
  String failedToLoadBackups(String error);

  /// No description provided for @saveConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Save Configuration'**
  String get saveConfiguration;

  /// No description provided for @storagePermissionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Exporting backups to Internal Storage/Download requires \"All files access\".\n\nOnce granted, backups will survive app uninstall.'**
  String get storagePermissionExplanation;

  /// No description provided for @goAuthorize.
  ///
  /// In en, this message translates to:
  /// **'Grant Access'**
  String get goAuthorize;

  /// No description provided for @cornerRadiusLabel.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get cornerRadiusLabel;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorLabel;

  /// No description provided for @backgroundColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Background Pattern'**
  String get backgroundColorLabel;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @wallpaperSourceCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get wallpaperSourceCustom;

  /// No description provided for @appliedLabel.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get appliedLabel;

  /// No description provided for @applyFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply failed'**
  String get applyFailedLabel;

  /// No description provided for @applyLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyLabel;

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentLabel;

  /// No description provided for @wallpaperPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Next\" to preview a new wallpaper'**
  String get wallpaperPreviewHint;

  /// No description provided for @previewLoadedApplyHint.
  ///
  /// In en, this message translates to:
  /// **'Preview loaded, tap Apply to use'**
  String get previewLoadedApplyHint;

  /// No description provided for @fetchFailedWallpaperUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Fetch failed, wallpaper unchanged'**
  String get fetchFailedWallpaperUnchanged;

  /// No description provided for @wallpaperCategoryMultiSelect.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper Categories (multi-select)'**
  String get wallpaperCategoryMultiSelect;

  /// No description provided for @loadingCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading categories…'**
  String get loadingCategoriesLabel;

  /// No description provided for @failedToLoadCategories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories, check your network'**
  String get failedToLoadCategories;

  /// No description provided for @failedToLoadCategoriesWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories ({error}), check your network'**
  String failedToLoadCategoriesWithError(String error);

  /// No description provided for @invalidUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Invalid URL: must be a full address starting with http:// or https://'**
  String get invalidUrlHint;

  /// No description provided for @screensaverTimeoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Screensaver Timeout'**
  String get screensaverTimeoutLabel;

  /// No description provided for @offLabel.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get offLabel;

  /// No description provided for @minutesCount.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesCount(String minutes);

  /// No description provided for @themeNameModern.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get themeNameModern;

  /// No description provided for @themeNamePremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get themeNamePremium;

  /// No description provided for @themeNameGlow.
  ///
  /// In en, this message translates to:
  /// **'Glow'**
  String get themeNameGlow;

  /// No description provided for @themeNameSquircle.
  ///
  /// In en, this message translates to:
  /// **'Squircle'**
  String get themeNameSquircle;

  /// No description provided for @themeNameClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get themeNameClassic;

  /// No description provided for @themeNameMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get themeNameMinimal;

  /// No description provided for @themeNameCapsule.
  ///
  /// In en, this message translates to:
  /// **'Capsule'**
  String get themeNameCapsule;

  /// No description provided for @todayWeatherLabel.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Weather'**
  String get todayWeatherLabel;

  /// No description provided for @todayCondition.
  ///
  /// In en, this message translates to:
  /// **'Today: {condition}'**
  String todayCondition(String condition);

  /// No description provided for @noDataLabel.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noDataLabel;

  /// No description provided for @airQualityLabel.
  ///
  /// In en, this message translates to:
  /// **'Air Quality'**
  String get airQualityLabel;

  /// No description provided for @refreshWeatherLabel.
  ///
  /// In en, this message translates to:
  /// **'Refresh Weather'**
  String get refreshWeatherLabel;

  /// No description provided for @cityDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityDialogTitle;

  /// No description provided for @cityInputHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Beijing'**
  String get cityInputHint;

  /// No description provided for @weekdayCondition.
  ///
  /// In en, this message translates to:
  /// **'{weekday} {condition}'**
  String weekdayCondition(String weekday, String condition);

  /// No description provided for @lunarDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Lunar {month}-{day}'**
  String lunarDateLabel(String month, String day);

  /// No description provided for @wuxingChongshaLabel.
  ///
  /// In en, this message translates to:
  /// **'Elements: {nayin}   Clash: {chong}{sha}'**
  String wuxingChongshaLabel(String nayin, String chong, String sha);

  /// No description provided for @yiLabel.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get yiLabel;

  /// No description provided for @jiLabel.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get jiLabel;

  /// No description provided for @yearMonthFormat.
  ///
  /// In en, this message translates to:
  /// **'{year}/{month}'**
  String yearMonthFormat(String year, String month);

  /// No description provided for @calendarWeekday1.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get calendarWeekday1;

  /// No description provided for @calendarWeekday2.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get calendarWeekday2;

  /// No description provided for @calendarWeekday3.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get calendarWeekday3;

  /// No description provided for @calendarWeekday4.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get calendarWeekday4;

  /// No description provided for @calendarWeekday5.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get calendarWeekday5;

  /// No description provided for @calendarWeekday6.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get calendarWeekday6;

  /// No description provided for @calendarWeekday7.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get calendarWeekday7;

  /// No description provided for @weatherClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get weatherClear;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly Cloudy'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherOvercast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get weatherOvercast;

  /// No description provided for @weatherFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get weatherFog;

  /// No description provided for @weatherDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get weatherDrizzle;

  /// No description provided for @weatherFreezingDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Freezing Drizzle'**
  String get weatherFreezingDrizzle;

  /// No description provided for @weatherLightRain.
  ///
  /// In en, this message translates to:
  /// **'Light Rain'**
  String get weatherLightRain;

  /// No description provided for @weatherRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherRain;

  /// No description provided for @weatherHeavyRain.
  ///
  /// In en, this message translates to:
  /// **'Heavy Rain'**
  String get weatherHeavyRain;

  /// No description provided for @weatherFreezingRain.
  ///
  /// In en, this message translates to:
  /// **'Freezing Rain'**
  String get weatherFreezingRain;

  /// No description provided for @weatherLightSnow.
  ///
  /// In en, this message translates to:
  /// **'Light Snow'**
  String get weatherLightSnow;

  /// No description provided for @weatherSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get weatherSnow;

  /// No description provided for @weatherHeavySnow.
  ///
  /// In en, this message translates to:
  /// **'Heavy Snow'**
  String get weatherHeavySnow;

  /// No description provided for @weatherRainShowers.
  ///
  /// In en, this message translates to:
  /// **'Rain Showers'**
  String get weatherRainShowers;

  /// No description provided for @weatherHeavyRainShowers.
  ///
  /// In en, this message translates to:
  /// **'Heavy Rain Showers'**
  String get weatherHeavyRainShowers;

  /// No description provided for @weatherSnowShowers.
  ///
  /// In en, this message translates to:
  /// **'Snow Showers'**
  String get weatherSnowShowers;

  /// No description provided for @weatherThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get weatherThunderstorm;

  /// No description provided for @weatherThunderstormHail.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm with Hail'**
  String get weatherThunderstormHail;

  /// No description provided for @weatherDefault.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get weatherDefault;

  /// No description provided for @aqiGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get aqiGood;

  /// No description provided for @aqiModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get aqiModerate;

  /// No description provided for @aqiUnhealthyForSensitive.
  ///
  /// In en, this message translates to:
  /// **'Unhealthy for Sensitive Groups'**
  String get aqiUnhealthyForSensitive;

  /// No description provided for @aqiUnhealthy.
  ///
  /// In en, this message translates to:
  /// **'Unhealthy'**
  String get aqiUnhealthy;

  /// No description provided for @aqiVeryUnhealthy.
  ///
  /// In en, this message translates to:
  /// **'Very Unhealthy'**
  String get aqiVeryUnhealthy;

  /// No description provided for @aqiHazardous.
  ///
  /// In en, this message translates to:
  /// **'Hazardous'**
  String get aqiHazardous;

  /// No description provided for @weekdayShort1.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayShort1;

  /// No description provided for @weekdayShort2.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayShort2;

  /// No description provided for @weekdayShort3.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayShort3;

  /// No description provided for @weekdayShort4.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayShort4;

  /// No description provided for @weekdayShort5.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayShort5;

  /// No description provided for @weekdayShort6.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdayShort6;

  /// No description provided for @weekdayShort7.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdayShort7;

  /// No description provided for @dateMonthDayFormat.
  ///
  /// In en, this message translates to:
  /// **'{month}/{day}'**
  String dateMonthDayFormat(String month, String day);

  /// No description provided for @weekdayLong1.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayLong1;

  /// No description provided for @weekdayLong2.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayLong2;

  /// No description provided for @weekdayLong3.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayLong3;

  /// No description provided for @weekdayLong4.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayLong4;

  /// No description provided for @weekdayLong5.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayLong5;

  /// No description provided for @weekdayLong6.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdayLong6;

  /// No description provided for @weekdayLong7.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdayLong7;

  /// No description provided for @screensaverDateFormat.
  ///
  /// In en, this message translates to:
  /// **'{weekday}  {month}/{day}'**
  String screensaverDateFormat(String weekday, String month, String day);

  /// No description provided for @clockStyleMinimalTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get clockStyleMinimalTitle;

  /// No description provided for @clockStyleMinimalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Thin, elegant font (Default)'**
  String get clockStyleMinimalSubtitle;

  /// No description provided for @clockStyleBoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get clockStyleBoldTitle;

  /// No description provided for @clockStyleBoldSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Thick, highly visible font'**
  String get clockStyleBoldSubtitle;

  /// No description provided for @clockStyleRetroTitle.
  ///
  /// In en, this message translates to:
  /// **'Retro'**
  String get clockStyleRetroTitle;

  /// No description provided for @clockStyleRetroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monospaced, retro terminal style'**
  String get clockStyleRetroSubtitle;

  /// No description provided for @clockStyleElegantTitle.
  ///
  /// In en, this message translates to:
  /// **'Elegant'**
  String get clockStyleElegantTitle;

  /// No description provided for @clockStyleElegantSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classic serif typeface'**
  String get clockStyleElegantSubtitle;

  /// No description provided for @clockStyleNeonTitle.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get clockStyleNeonTitle;

  /// No description provided for @clockStyleNeonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ultra-thin, glowing style'**
  String get clockStyleNeonSubtitle;

  /// No description provided for @clockStylePixelTitle.
  ///
  /// In en, this message translates to:
  /// **'Pixel'**
  String get clockStylePixelTitle;

  /// No description provided for @clockStylePixelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bold monospaced, arcade feel'**
  String get clockStylePixelSubtitle;

  /// No description provided for @clockStyleDigitalTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital'**
  String get clockStyleDigitalTitle;

  /// No description provided for @clockStyleDigitalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clean monospaced display'**
  String get clockStyleDigitalSubtitle;

  /// No description provided for @developedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Developed by LeanBitLab'**
  String get developedByLabel;

  /// No description provided for @aboutAppDescription.
  ///
  /// In en, this message translates to:
  /// **'A fast, private, and customizable open-source launcher designed for Android TV, Google TV, and Fire TV. 100% ad-free and tracker-free.'**
  String get aboutAppDescription;

  /// No description provided for @communityLinksLabel.
  ///
  /// In en, this message translates to:
  /// **'Community & Links'**
  String get communityLinksLabel;

  /// No description provided for @websiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteLabel;

  /// No description provided for @githubRepositoryLabel.
  ///
  /// In en, this message translates to:
  /// **'GitHub Repository'**
  String get githubRepositoryLabel;

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @checkUpdateLabel.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkUpdateLabel;

  /// No description provided for @donateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Support LTvLauncher'**
  String get donateDialogTitle;

  /// No description provided for @donateScanHint.
  ///
  /// In en, this message translates to:
  /// **'Scan with your phone camera to donate:'**
  String get donateScanHint;

  /// No description provided for @openInBrowserLabel.
  ///
  /// In en, this message translates to:
  /// **'Open in Browser'**
  String get openInBrowserLabel;

  /// No description provided for @grantUsagePermissionLabel.
  ///
  /// In en, this message translates to:
  /// **'Grant Usage Permission'**
  String get grantUsagePermissionLabel;

  /// No description provided for @dataUsageDailyLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily: '**
  String get dataUsageDailyLabel;

  /// No description provided for @dataUsageWeeklyLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly: '**
  String get dataUsageWeeklyLabel;

  /// No description provided for @dataUsageMonthlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly: '**
  String get dataUsageMonthlyLabel;

  /// No description provided for @serverRecommendedLabel.
  ///
  /// In en, this message translates to:
  /// **'Server Recommended'**
  String get serverRecommendedLabel;

  /// No description provided for @downloadProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}  {progress}'**
  String downloadProgressLabel(String name, String progress);

  /// No description provided for @cityCurrent.
  ///
  /// In en, this message translates to:
  /// **'City: {city}'**
  String cityCurrent(String city);

  /// No description provided for @about66tvTitle.
  ///
  /// In en, this message translates to:
  /// **'About 66TV'**
  String get about66tvTitle;

  /// No description provided for @about66tvDescription.
  ///
  /// In en, this message translates to:
  /// **'66TV is a fork of the LTvLauncher open-source project with the following enhancements:\n1. Home screen concept\n2. Enhanced wallpaper features\n3. App installation\n4. Native system settings integration\n5. Hot recommendations'**
  String get about66tvDescription;

  /// No description provided for @urlProbeChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get urlProbeChecking;

  /// No description provided for @urlProbeOk.
  ///
  /// In en, this message translates to:
  /// **'✅ URL returns an image'**
  String get urlProbeOk;

  /// No description provided for @urlProbeFail.
  ///
  /// In en, this message translates to:
  /// **'❌ URL unreachable or not an image'**
  String get urlProbeFail;

  /// No description provided for @doubanHotMovies.
  ///
  /// In en, this message translates to:
  /// **'Hot Movies'**
  String get doubanHotMovies;

  /// No description provided for @doubanHotTvShows.
  ///
  /// In en, this message translates to:
  /// **'Hot TV Shows'**
  String get doubanHotTvShows;

  /// No description provided for @doubanNoRating.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get doubanNoRating;

  /// No description provided for @doubanTvBoxNotFound.
  ///
  /// In en, this message translates to:
  /// **'TVBox not found, cannot search'**
  String get doubanTvBoxNotFound;

  /// No description provided for @doubanDirector.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get doubanDirector;

  /// No description provided for @doubanWriters.
  ///
  /// In en, this message translates to:
  /// **'Writers'**
  String get doubanWriters;

  /// No description provided for @doubanCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get doubanCast;

  /// No description provided for @doubanGenre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get doubanGenre;

  /// No description provided for @doubanRegion.
  ///
  /// In en, this message translates to:
  /// **'Country/Region'**
  String get doubanRegion;

  /// No description provided for @doubanLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get doubanLanguage;

  /// No description provided for @doubanRelease.
  ///
  /// In en, this message translates to:
  /// **'Release Date'**
  String get doubanRelease;

  /// No description provided for @doubanDuration.
  ///
  /// In en, this message translates to:
  /// **'Runtime'**
  String get doubanDuration;

  /// No description provided for @doubanEpisodesInfo.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get doubanEpisodesInfo;

  /// No description provided for @doubanAka.
  ///
  /// In en, this message translates to:
  /// **'Also Known As'**
  String get doubanAka;

  /// No description provided for @doubanOriginalTitle.
  ///
  /// In en, this message translates to:
  /// **'Original Title'**
  String get doubanOriginalTitle;

  /// No description provided for @doubanImdb.
  ///
  /// In en, this message translates to:
  /// **'IMDb'**
  String get doubanImdb;

  /// No description provided for @doubanRating.
  ///
  /// In en, this message translates to:
  /// **'Douban Rating'**
  String get doubanRating;

  /// No description provided for @doubanRatingCountSuffix.
  ///
  /// In en, this message translates to:
  /// **' ratings'**
  String get doubanRatingCountSuffix;

  /// No description provided for @doubanStarUnit.
  ///
  /// In en, this message translates to:
  /// **'star'**
  String get doubanStarUnit;

  /// No description provided for @doubanNoDistribution.
  ///
  /// In en, this message translates to:
  /// **'No rating distribution'**
  String get doubanNoDistribution;

  /// No description provided for @doubanBetterThan.
  ///
  /// In en, this message translates to:
  /// **'Better than {percent}% of {type}'**
  String doubanBetterThan(String percent, String type);

  /// No description provided for @doubanIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Synopsis'**
  String doubanIntroTitle(String title);

  /// No description provided for @doubanNoIntro.
  ///
  /// In en, this message translates to:
  /// **'No synopsis available'**
  String get doubanNoIntro;

  /// No description provided for @doubanNoPoster.
  ///
  /// In en, this message translates to:
  /// **'No poster'**
  String get doubanNoPoster;

  /// No description provided for @doubanWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get doubanWatch;

  /// No description provided for @doubanBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get doubanBack;

  /// No description provided for @doubanHint.
  ///
  /// In en, this message translates to:
  /// **'OK: search in TVBox  |  Long press / menu: details'**
  String get doubanHint;

  /// No description provided for @doubanClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get doubanClose;

  /// No description provided for @appUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get appUpdateTitle;

  /// No description provided for @appUpdateCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get appUpdateCurrentLabel;

  /// No description provided for @appUpdateNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get appUpdateNewLabel;

  /// No description provided for @appUpdateNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get appUpdateNotesLabel;

  /// No description provided for @appUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Upgrade now'**
  String get appUpdateNow;

  /// No description provided for @appUpdateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get appUpdateLater;

  /// No description provided for @appUpdateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get appUpdateDownloading;

  /// No description provided for @appUpdateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your network and retry.'**
  String get appUpdateDownloadFailed;

  /// No description provided for @appUpdateNeedPermission.
  ///
  /// In en, this message translates to:
  /// **'Upgrade requires the \"install unknown apps\" permission.'**
  String get appUpdateNeedPermission;

  /// No description provided for @appUpdateWaitingPermission.
  ///
  /// In en, this message translates to:
  /// **'Waiting for permission…'**
  String get appUpdateWaitingPermission;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'de', 'en', 'es', 'fr', 'he', 'hi', 'it', 'ja', 'ko', 'pt', 'ru', 'sl', 'tr', 'uk', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'he': return AppLocalizationsHe();
    case 'hi': return AppLocalizationsHi();
    case 'it': return AppLocalizationsIt();
    case 'ja': return AppLocalizationsJa();
    case 'ko': return AppLocalizationsKo();
    case 'pt': return AppLocalizationsPt();
    case 'ru': return AppLocalizationsRu();
    case 'sl': return AppLocalizationsSl();
    case 'tr': return AppLocalizationsTr();
    case 'uk': return AppLocalizationsUk();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
