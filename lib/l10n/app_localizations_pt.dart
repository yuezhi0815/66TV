import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get aboutFlauncher => 'Sobre o LTvLauncher';

  @override
  String get addCategory => 'Adicionar categoria';

  @override
  String get addSection => 'Adicionar seção';

  @override
  String get alphabetical => 'Alfabético';

  @override
  String get appCardHighlightAnimation => 'Animação de destaque do cartão do app';

  @override
  String get appInfo => 'Informações do app';

  @override
  String get appKeyClick => 'Som de clique ao pressionar tecla';

  @override
  String get applications => 'Aplicativos';

  @override
  String get autoHideAppBar => 'Ocultar barra de status automaticamente';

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
  String get backButtonAction => 'Ação do botão voltar';

  @override
  String get category => 'Categoria';

  @override
  String get categories => 'Categorias';

  @override
  String get columnCount => 'Contagem de colunas';

  @override
  String get date => 'Data';

  @override
  String get dateAndTimeFormat => 'Formato de data e hora';

  @override
  String get delete => 'Excluir';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Não fazer nada';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'Mostrar protetor de tela';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Mostrar relógio';

  @override
  String get dialogTextNoFileExplorer => 'Por favor, instale um explorador de arquivos para escolher uma imagem.';

  @override
  String get dialogTitleBackButtonAction => 'Escolha a ação do botão voltar';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Categoria)';
  }

  @override
  String formattedDate(String dateString) {
    return 'Data formatada: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'Hora formatada: $timeString';
  }

  @override
  String get gradient => 'Gradiente';

  @override
  String get favoriteApps => 'Apps favoritos';

  @override
  String get grid => 'Grade';

  @override
  String get height => 'Altura';

  @override
  String get hide => 'Ocultar';

  @override
  String get hiddenApplications => 'Apps ocultos';

  @override
  String get launcherSections => 'Seções';

  @override
  String get layout => 'Layout';

  @override
  String get loading => 'Carregando';

  @override
  String get manual => 'Manual';

  @override
  String get modifySection => 'Modificar seção';

  @override
  String get mustNotBeEmpty => 'Não pode estar vazio';

  @override
  String get name => 'Nome';

  @override
  String get newSection => 'Nova seção';

  @override
  String get noDateFormatSpecified => 'Nenhum formato de data especificado';

  @override
  String get noTimeFormatSpecified => 'Nenhum formato de hora especificado';

  @override
  String get nonTvApplications => 'Apps não-TV';

  @override
  String get open => 'Abrir';

  @override
  String get orSelectFormatSpecifiers => 'Ou selecione especificadores de formato';

  @override
  String get picture => 'Imagem';

  @override
  String removeFrom(String name) {
    return 'Remover de $name';
  }

  @override
  String get renameCategory => 'Renomear categoria';

  @override
  String get reorder => 'Reordenar';

  @override
  String get row => 'Linha';

  @override
  String get rowHeight => 'Altura da linha';

  @override
  String get save => 'Salvar';

  @override
  String get spacer => 'Espaçador';

  @override
  String get spacerMaxHeightRequirement => 'Deve ser maior que 0 e menor ou igual a 500';

  @override
  String get statusBar => 'Barra de status';

  @override
  String get live => 'Live';

  @override
  String get settings => 'Configurações';

  @override
  String get show => 'Mostrar';

  @override
  String get showCategoryTitles => 'Mostrar títulos das categorias';

  @override
  String get showCategoryAppCount => 'Mostrar contagem de apps nas categorias';

  @override
  String get themes => 'Temas';

  @override
  String get hideHighlightOutlineOnHomescreen => 'Ocultar contorno de destaque na tela inicial';

  @override
  String get appSelectorTransitionAnimation => 'Animação de transição do seletor de apps';

  @override
  String get sort => 'Ordenar';

  @override
  String get systemSettings => 'Configurações do sistema';

  @override
  String get developerOptions => 'Developer options';

  @override
  String textAboutDialog(String repoUrl) {
    return 'O LTvLauncher é um launcher open-source personalizado para Android TV, baseado no FLauncher.\n\nDesenvolvido por LeanBitLab.\nCódigo-fonte disponível em $repoUrl.';
  }

  @override
  String get textEmptyCategory => 'Esta categoria está vazia.';

  @override
  String get time => 'Hora';

  @override
  String get titleStatusBarSettingsPage => 'Escolha o que exibir na barra de status';

  @override
  String get tvApplications => 'Apps de TV';

  @override
  String get type => 'Tipo';

  @override
  String get typeInTheDateFormat => 'Digite o formato de data';

  @override
  String get typeInTheHourFormat => 'Digite o formato de hora';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String get wallpaper => 'Papel de parede';

  @override
  String get wallpaperBlur => 'Blur';

  @override
  String get wallpaperBlurOff => 'Off';

  @override
  String get withEllipsisAddTo => 'Adicionar a...';

  @override
  String get timeBasedWallpaper => 'Papel de parede baseado no tempo';

  @override
  String get pickDayWallpaper => 'Escolher papel de parede diurno';

  @override
  String get pickNightWallpaper => 'Escolher papel de parede noturno';

  @override
  String get accessibility => 'Acessibilidade';

  @override
  String get defaultLauncherIsDefault => 'LTvLauncher é o launcher padrão';

  @override
  String get defaultLauncherNotDefault => 'LTvLauncher não é o launcher padrão';

  @override
  String get setAsDefaultLauncher => 'Definir como launcher padrão';

  @override
  String get defaultLauncherDescription => 'Quando definido como launcher padrão, o botão Home sempre retornará ao LTvLauncher. A TV também iniciará diretamente no LTvLauncher.';

  @override
  String get inputs => 'Entradas';

  @override
  String get inputSources => 'Fontes de entrada';

  @override
  String get backupAndRestore => 'Backup e Restauração';

  @override
  String get exportBackup => 'Exportar Backup';

  @override
  String get importBackup => 'Importar Backup';

  @override
  String exportSuccess(String path) {
    return 'Backup exportado com sucesso para $path';
  }

  @override
  String get importSuccess => 'Backup importado com sucesso';

  @override
  String get importConfirm => 'Tem certeza de que deseja importar o backup? Isso substituirá suas configurações e layout atuais.';

  @override
  String importError(String error) {
    return 'Falha ao importar backup: $error';
  }

  @override
  String exportError(String error) {
    return 'Falha ao exportar backup: $error';
  }

  @override
  String get shareBackup => 'Compartilhar Backup';

  @override
  String get shareBackupDescription => 'Compartilhar backup com outros dispositivos na rede local';

  @override
  String get stopSharing => 'Parar Compartilhamento';

  @override
  String get localNetworkSharingActive => 'O compartilhamento na rede local está ativo!';

  @override
  String get localNetworkSharingInstructions => 'Conecte outro dispositivo à mesma rede Wi-Fi e abra a seguinte URL em um navegador da web:';

  @override
  String get localNetworkSharingDetails => 'Aqui você pode baixar as configurações/layout da sua TV ou enviar um arquivo de backup de volta para esta TV.';

  @override
  String failedToStartServer(String error) {
    return 'Falha ao iniciar o servidor de compartilhamento: $error';
  }

  @override
  String get notificationBell => 'Sino de Notificação';

  @override
  String get autoHideNotificationBell => 'Ocultar Sino de Notificação automaticamente';

  @override
  String get continueWatching => 'Continuar assistindo';

  @override
  String get showContinueWatchingOnHome => 'Mostrar Continuar assistindo na tela inicial';

  @override
  String get permissionDeniedContinueWatching => 'Permissão necessária para mostrar Continuar assistindo';

  @override
  String get interface => 'Interface';

  @override
  String get system => 'Sistema';

  @override
  String get accentColor => 'Cor de destaque';

  @override
  String get miscellaneous => 'Diversos';

  @override
  String get brightnessScheduler => 'Agendador de brilho';

  @override
  String get screensaverSettings => 'Configurações do protetor de tela';

  @override
  String get screensaverClockStyle => 'Estilo de relógio do protetor de tela';

  @override
  String get screensaverAnimation => 'Animação do protetor de tela';

  @override
  String get screensaverAnimationBounce => 'Salto DVD';

  @override
  String get screensaverAnimationBounceSubtitle => 'Salto clássico de logo DVD com mudança de cor nas bordas';

  @override
  String get screensaverAnimationFade => 'Esmaecimento sutil';

  @override
  String get screensaverAnimationFadeSubtitle => 'Esmaecimento suave em novas posições';

  @override
  String get screensaverAnimationScatter => 'Dispersão de caracteres';

  @override
  String get screensaverAnimationScatterSubtitle => 'Caracteres saltitantes divertidos';

  @override
  String get dataUsagePeriod => 'Período de uso de dados';

  @override
  String get notificationAccess => 'Acesso a notificações';

  @override
  String get notificationAccessPrompt => 'Notification access needs to be enabled in system settings. Open settings now?';

  @override
  String get granted => 'Concedido';

  @override
  String get permissionRequired => 'Permissão Necessária';

  @override
  String get systemWidePopupAlert => 'Alerta pop-up de todo o sistema';

  @override
  String get overlayPermissionRequired => 'Permissão de sobreposição necessária';

  @override
  String get enabled => 'Ativado';

  @override
  String get notEnabled => 'Not set';

  @override
  String get disabled => 'Desativado';

  @override
  String get showAppNamesBelowIcons => 'Mostrar nomes dos apps abaixo dos ícones';

  @override
  String get dataUsage => 'Uso de dados';

  @override
  String get networkIndicator => 'Indicador de rede';

  @override
  String get homeButtonFix => 'Correção do botão Home (Google TV)';

  @override
  String get startOnBoot => 'Iniciar ao ligar (Google TV / Fire TV)';

  @override
  String get appLanguage => 'Idioma';

  @override
  String get systemDefault => 'Padrão do sistema';

  @override
  String get english => 'Inglês';

  @override
  String get spanish => 'Espanhol';

  @override
  String get ukrainian => 'Ucraniano';

  @override
  String get chinese => 'Chinês';

  @override
  String get french => 'Francês';

  @override
  String get german => 'Alemão';

  @override
  String get japanese => 'Japonês';

  @override
  String get portuguese => 'Português';

  @override
  String get russian => 'Russo';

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
  String get hebrew => 'Hebraico';

  @override
  String get hidePersistentNotifications => 'Ocultar notificações persistentes';

  @override
  String get hidePersistentNotificationsDesc => 'Ocultar notificações de serviços em segundo plano e do sistema';

  @override
  String get blockedNotificationApps => 'Aplicativos bloqueados';

  @override
  String get blockAppNotifications => 'Bloquear notificações';

  @override
  String get unblockAppNotifications => 'Desbloquear notificações';

  @override
  String get noBlockedApps => 'Nenhum aplicativo bloqueado';

  @override
  String get persistentNotification => 'Persistente';

  @override
  String get unblockAll => 'Desbloquear tudo';

  @override
  String get weather => 'Clima';

  @override
  String get showWeatherWarnings => 'Mostrar alertas de chuva e clima';

  @override
  String get temperatureUnit => 'Unidade de temperatura';

  @override
  String get celsius => 'Celsius (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get breezyWeatherSetupHint => 'Instale o Breezy Weather e ative o \'Compartilhamento local de dados\' / \'Gadgetbridge\' nas configurações para ver o clima e alertas de chuva.';

  @override
  String get displayAndScreensaver => 'Tela e protetor de tela';

  @override
  String get notifications => 'Notificações';

  @override
  String get continueWatchingDescription => 'Mostrar filmes e programas assistidos recentemente na tela inicial';

  @override
  String get continueWatchingPermissionDesc => 'É necessária uma permissão especial para ler o histórico de reprodução:';

  @override
  String get requestPermission => 'Solicitar permissão';

  @override
  String get dismiss => 'Descartar';

  @override
  String get openApp => 'Abrir';

  @override
  String get notificationOptions => 'Opções de notificação';

  @override
  String get noBlockedAppsDesc => 'Todos os aplicativos estão atualmente autorizados a exibir notificações';

  @override
  String get notificationsAllowed => 'Notificações permitidas';

  @override
  String get notificationsBlocked => 'Notificações bloqueadas';

  @override
  String get dpadDismissHint => 'Esquerda: Descartar • OK: Opções';

  @override
  String get autoAddNewApps => 'Adicionar aplicativos recém-instalados ao launcher';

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
