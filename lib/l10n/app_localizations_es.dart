import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get aboutFlauncher => 'Acerca de LTvLauncher';

  @override
  String get addCategory => 'Agregar categoría';

  @override
  String get addSection => 'Agregar sección';

  @override
  String get alphabetical => 'Alfabético';

  @override
  String get appCardHighlightAnimation => 'Resaltar aplicaciones';

  @override
  String get appInfo => 'Datos de la aplicación';

  @override
  String get appKeyClick => 'Sonido al presionar una tecla';

  @override
  String get applications => 'Aplicaciones';

  @override
  String get autoHideAppBar => 'Ocultar barra de estado automáticamente';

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
  String get backButtonAction => 'Acción del botón \'Atrás\'';

  @override
  String get category => 'Categoría';

  @override
  String get categories => 'Categorías';

  @override
  String get columnCount => 'Cantidad de columnas';

  @override
  String get date => 'Fecha';

  @override
  String get dateAndTimeFormat => 'Formato de fecha y hora';

  @override
  String get delete => 'Eliminar';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Nada';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'Mostrar salvapantallas';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Mostrar reloj';

  @override
  String get dialogTextNoFileExplorer => 'Por favor, instale un gestor de archivos para seleccionar una imagen.';

  @override
  String get dialogTitleBackButtonAction => 'Elegir la acción del botón \'Atrás\'';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Categoría)';
  }

  @override
  String formattedDate(String dateString) {
    return 'Fecha con formato: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'Hora con formato: $timeString';
  }

  @override
  String get gradient => 'Gradiente';

  @override
  String get favoriteApps => 'Apps Favoritas';

  @override
  String get grid => 'Cuadrícula';

  @override
  String get height => 'Altura';

  @override
  String get hide => 'Ocultar';

  @override
  String get hiddenApplications => 'Aplicaciones ocultas';

  @override
  String get launcherSections => 'Secciones';

  @override
  String get layout => 'Distribución';

  @override
  String get loading => 'Cargando';

  @override
  String get manual => 'Manual';

  @override
  String get modifySection => 'Modificar sección';

  @override
  String get mustNotBeEmpty => 'No debe estar vacío';

  @override
  String get name => 'Nombre';

  @override
  String get newSection => 'Nueva sección';

  @override
  String get noDateFormatSpecified => 'Sin formato de fecha';

  @override
  String get noTimeFormatSpecified => 'Sin formato de hora';

  @override
  String get nonTvApplications => 'Otras aplicaciones';

  @override
  String get open => 'Abrir';

  @override
  String get orSelectFormatSpecifiers => 'O seleccione especificadores de formato';

  @override
  String get picture => 'Imagen';

  @override
  String removeFrom(String name) {
    return 'Eliminar de $name';
  }

  @override
  String get renameCategory => 'Renombrar categoría';

  @override
  String get reorder => 'Reordenar';

  @override
  String get row => 'Fila';

  @override
  String get rowHeight => 'Altura de fila';

  @override
  String get save => 'Guardar';

  @override
  String get spacer => 'Espaciador';

  @override
  String get spacerMaxHeightRequirement => 'Debe ser mayor a cero y menor o igual a 500';

  @override
  String get statusBar => 'Barra de estado';

  @override
  String get live => 'Live';

  @override
  String get settings => 'Ajustes';

  @override
  String get show => 'Mostrar';

  @override
  String get showCategoryTitles => 'Mostrar títulos de categorías';

  @override
  String get showCategoryAppCount => 'Mostrar recuento de aplicaciones en categorías';

  @override
  String get themes => 'Temas';

  @override
  String get hideHighlightOutlineOnHomescreen => 'Ocultar el contorno de resaltado en la pantalla de inicio';

  @override
  String get appSelectorTransitionAnimation => 'Animación de transición del selector de aplicaciones';

  @override
  String get sort => 'Orden';

  @override
  String get systemSettings => 'Ajustes del sistema';

  @override
  String get developerOptions => 'Developer options';

  @override
  String textAboutDialog(String repoUrl) {
    return 'LTvLauncher es un lanzador de código abierto personalizado para Android TV, basado en FLauncher.\n\nDesarrollado por LeanBitLab.\nCódigo fuente disponible en $repoUrl.';
  }

  @override
  String get textEmptyCategory => 'Esta categoría está vacía.';

  @override
  String get time => 'Hora';

  @override
  String get titleStatusBarSettingsPage => 'Elija la información a mostrar en la barra de estado';

  @override
  String get tvApplications => 'Aplicaciones del televisor';

  @override
  String get type => 'Tipo';

  @override
  String get typeInTheDateFormat => 'Escriba el formato de fecha';

  @override
  String get typeInTheHourFormat => 'Escriba el formato de hora';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String get wallpaper => 'Fondo de pantalla';

  @override
  String get wallpaperBlur => 'Blur';

  @override
  String get wallpaperBlurOff => 'Off';

  @override
  String get withEllipsisAddTo => 'Añadir a...';

  @override
  String get timeBasedWallpaper => 'Fondo de pantalla según hora';

  @override
  String get pickDayWallpaper => 'Elegir fondo de pantalla diurno';

  @override
  String get pickNightWallpaper => 'Elegir fondo de pantalla nocturno';

  @override
  String get accessibility => 'Accesibilidad';

  @override
  String get defaultLauncherIsDefault => 'LTvLauncher es el lanzador predeterminado';

  @override
  String get defaultLauncherNotDefault => 'LTvLauncher no es el lanzador predeterminado';

  @override
  String get setAsDefaultLauncher => 'Establecer como lanzador predeterminado';

  @override
  String get defaultLauncherDescription => 'Cuando se establece como lanzador predeterminado, el botón de inicio siempre regresará a LTvLauncher. El TV también iniciará directamente en LTvLauncher.';

  @override
  String get inputs => 'Entradas';

  @override
  String get inputSources => 'Fuentes de Entrada';

  @override
  String get backupAndRestore => 'Copia de seguridad y restauración';

  @override
  String get exportBackup => 'Exportar copia de seguridad';

  @override
  String get importBackup => 'Importar copia de seguridad';

  @override
  String exportSuccess(String path) {
    return 'Copia de seguridad exportada con éxito a $path';
  }

  @override
  String get importSuccess => 'Copia de seguridad importada con éxito';

  @override
  String get importConfirm => '¿Está seguro de que desea importar la copia de seguridad? Esto sobrescribirá su configuración y diseño actuales.';

  @override
  String importError(String error) {
    return 'Error al importar la copia de seguridad: $error';
  }

  @override
  String exportError(String error) {
    return 'Error al exportar la copia de seguridad: $error';
  }

  @override
  String get shareBackup => 'Compartir copia';

  @override
  String get shareBackupDescription => 'Comparta la copia de seguridad con otros dispositivos en la red local';

  @override
  String get stopSharing => 'Detener uso compartido';

  @override
  String get localNetworkSharingActive => '¡El uso compartido en red local está activo!';

  @override
  String get localNetworkSharingInstructions => 'Conecte otro dispositivo a la misma red Wi-Fi y abra la siguiente URL en un navegador web:';

  @override
  String get localNetworkSharingDetails => 'Aquí puede descargar la configuración/diseño de su TV o subir un archivo de copia de seguridad a esta TV.';

  @override
  String failedToStartServer(String error) {
    return 'Error al iniciar el servidor de uso compartido: $error';
  }

  @override
  String get notificationBell => 'Campana de notificaciones';

  @override
  String get autoHideNotificationBell => 'Ocultar campana de notificaciones automáticamente';

  @override
  String get continueWatching => 'Continuar viendo';

  @override
  String get showContinueWatchingOnHome => 'Mostrar Continuar viendo en Inicio';

  @override
  String get permissionDeniedContinueWatching => 'Se requiere permiso para mostrar Continuar viendo';

  @override
  String get interface => 'Interfaz';

  @override
  String get system => 'Sistema';

  @override
  String get accentColor => 'Color de acento';

  @override
  String get miscellaneous => 'Miscelánea';

  @override
  String get brightnessScheduler => 'Programador de brillo';

  @override
  String get screensaverSettings => 'Ajustes del salvapantallas';

  @override
  String get screensaverClockStyle => 'Estilo de reloj del salvapantallas';

  @override
  String get screensaverAnimation => 'Animación del salvapantallas';

  @override
  String get screensaverAnimationBounce => 'Rebote DVD';

  @override
  String get screensaverAnimationBounceSubtitle => 'Rebote clásico de logotipo DVD con cambio de color al chocar';

  @override
  String get screensaverAnimationFade => 'Desvanecimiento sutil';

  @override
  String get screensaverAnimationFadeSubtitle => 'Desvanecimiento suave en nuevas posiciones';

  @override
  String get screensaverAnimationScatter => 'Dispersión de caracteres';

  @override
  String get screensaverAnimationScatterSubtitle => 'Caracteres animados que rebotan';

  @override
  String get dataUsagePeriod => 'Período de uso de datos';

  @override
  String get notificationAccess => 'Acceso a notificaciones';

  @override
  String get notificationAccessPrompt => 'Notification access needs to be enabled in system settings. Open settings now?';

  @override
  String get granted => 'Concedido';

  @override
  String get permissionRequired => 'Permiso requerido';

  @override
  String get systemWidePopupAlert => 'Alerta emergente del sistema';

  @override
  String get overlayPermissionRequired => 'Permiso de superposición requerido';

  @override
  String get enabled => 'Habilitado';

  @override
  String get notEnabled => 'Not set';

  @override
  String get disabled => 'Deshabilitado';

  @override
  String get showAppNamesBelowIcons => 'Mostrar nombres debajo de los iconos';

  @override
  String get dataUsage => 'Uso de datos';

  @override
  String get networkIndicator => 'Indicador de red';

  @override
  String get homeButtonFix => 'Corrección del botón Inicio (Google TV)';

  @override
  String get startOnBoot => 'Iniciar al encender (Google TV / Fire TV)';

  @override
  String get appLanguage => 'Idioma';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get ukrainian => 'Ucraniano';

  @override
  String get chinese => 'Chino';

  @override
  String get french => 'Francés';

  @override
  String get german => 'Alemán';

  @override
  String get japanese => 'Japonés';

  @override
  String get portuguese => 'Portugués';

  @override
  String get russian => 'Ruso';

  @override
  String get italian => 'Italiano';

  @override
  String get hindi => 'Hindi';

  @override
  String get korean => 'Coreano';

  @override
  String get arabic => 'Árabe';

  @override
  String get turkish => 'Turco';

  @override
  String get slovenian => 'Esloveno';

  @override
  String get hebrew => 'Hebreo';

  @override
  String get hidePersistentNotifications => 'Ocultar notificaciones persistentes';

  @override
  String get hidePersistentNotificationsDesc => 'Ocultar notificaciones de servicios en segundo plano y del sistema';

  @override
  String get blockedNotificationApps => 'Aplicaciones bloqueadas';

  @override
  String get blockAppNotifications => 'Bloquear notificaciones';

  @override
  String get unblockAppNotifications => 'Desbloquear notificaciones';

  @override
  String get noBlockedApps => 'No hay aplicaciones bloqueadas';

  @override
  String get persistentNotification => 'Persistente';

  @override
  String get unblockAll => 'Desbloquear todo';

  @override
  String get weather => 'Clima';

  @override
  String get showWeatherWarnings => 'Mostrar alertas de lluvia y clima';

  @override
  String get temperatureUnit => 'Unidad de temperatura';

  @override
  String get celsius => 'Celsius (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get breezyWeatherSetupHint => 'Instala Breezy Weather y activa \'Compartir datos locales\' / \'Gadgetbridge\' en sus ajustes para ver el clima y avisos de lluvia.';

  @override
  String get displayAndScreensaver => 'Pantalla y salvapantallas';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get continueWatchingDescription => 'Mostrar películas y series vistas recientemente en la pantalla de inicio';

  @override
  String get continueWatchingPermissionDesc => 'Se requiere un permiso especial para leer el historial de reproducción de las aplicaciones de TV:';

  @override
  String get requestPermission => 'Solicitar permiso';

  @override
  String get dismiss => 'Descartar';

  @override
  String get openApp => 'Abrir';

  @override
  String get notificationOptions => 'Opciones de notificación';

  @override
  String get noBlockedAppsDesc => 'Todas las aplicaciones tienen permitido mostrar notificaciones';

  @override
  String get notificationsAllowed => 'Notificaciones permitidas';

  @override
  String get notificationsBlocked => 'Notificaciones bloqueadas';

  @override
  String get dpadDismissHint => 'Izquierda: Descartar • OK: Opciones';

  @override
  String get autoAddNewApps => 'Añadir aplicaciones recién instaladas al iniciador';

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
