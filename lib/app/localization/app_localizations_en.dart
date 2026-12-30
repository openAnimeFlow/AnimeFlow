// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get introExit => 'Exit';

  @override
  String get upscaleTitle => 'Upscaling';

  @override
  String get upscaleLightweight => 'Lightweight';

  @override
  String get upscaleEfficiency => 'Efficiency';

  @override
  String get upscaleQuality => 'Quality';

  @override
  String get upscaleLowPower => 'Low power';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get defaultCollectionCategory => 'Default collection category';

  @override
  String get defaultCollectionCategoryDescription =>
      'Choose the category shown on your collection page.';

  @override
  String get pageSettings => 'Page settings';

  @override
  String get startupPage => 'Startup page';

  @override
  String get startupPageDescription =>
      'Choose the page shown when the app starts. Changes take effect next time you start the app.';

  @override
  String get wallpaperImageSize => 'Image size';

  @override
  String get wallpaperBackdrop => 'Backdrop';

  @override
  String get wallpaperPoster => 'Poster';

  @override
  String wallpaperImageCount(int count) {
    return '$count images';
  }

  @override
  String get favoriteWallpapers => 'Favorite wallpapers';

  @override
  String get favoriteWallpapersSubtitle => 'Keep your favorite scenes close.';

  @override
  String favoriteWallpapersCount(int count) {
    return '$count anime';
  }

  @override
  String get favoriteWallpapersEmpty => 'No favorite wallpapers yet';

  @override
  String favoriteWallpapersRemoveConfirm(String name) {
    return 'Remove $name from your favorites?';
  }

  @override
  String get favoriteWallpapersEmptyHint => 'Save your favorite scenes from wallpaper details.';

  @override
  String get favoriteWallpapersExplore => 'Explore';

  @override
  String get favoriteWallpapersLoadMore => 'Load more';

  @override
  String get wallpaperDownload => 'Download wallpaper';

  @override
  String get wallpaperShare => 'Share';

  @override
  String get wallpaperCopyLink => 'Copy link';

  @override
  String get wallpaperMore => 'More wallpapers';

  @override
  String get wallpaperViewAnime => 'View anime';

  @override
  String get wallpaperPrevious => 'Previous image';

  @override
  String get wallpaperNext => 'Next image';

  @override
  String wallpaperThumbnail(int index) {
    return 'Image $index';
  }

  @override
  String get wallpaperActionFailed => 'Something went wrong. Please try again.';

  @override
  String get wallpapers => 'Wallpapers';

  @override
  String get changePassword => 'Change password';

  @override
  String get oldPassword => 'Current password';

  @override
  String get enterOldPassword => 'Please enter your current password';

  @override
  String get changePasswordDescription =>
      'Changing your password signs you out on all devices. Please log in again with your new password.';

  @override
  String get passwordChangeSuccess => 'Password changed. Please log in with your new password.';

  @override
  String get passwordChangeFailed => 'Failed to change password. Please try again.';

  @override
  String get generalSettingsTitle => 'General Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get echImageLoading => 'ECH image loading';

  @override
  String get echImageLoadingDescription => 'Access images on configured domains through ECH';

  @override
  String get echImageRoute => 'ECH image connection';

  @override
  String get echImageRouteHint =>
      'Add image domains to access through ECH. Configure IP addresses separately for each domain, or leave them empty to use DNS. Each domain must publish a usable ECH config.';

  @override
  String get echImageAddHost => 'Add domain';

  @override
  String get echImageDuplicateHost => 'Duplicate image domain';

  @override
  String get echImageHost => 'Image domain';

  @override
  String get echImageFixedIp => 'Fixed IP address';

  @override
  String get echImageAddIp => 'Add IP';

  @override
  String get echImageSave => 'Save';

  @override
  String get echImageRestoreDefaults => 'Restore defaults';

  @override
  String get echImageRestartRequired => 'Changes take effect after restarting the app.';

  @override
  String get echImageAutomaticIp => 'Resolve IP automatically';

  @override
  String get echImageInvalidHost => 'Enter a valid domain without a scheme or path';

  @override
  String get echImageIpRequired => 'IP address cannot be empty';

  @override
  String get echImageInvalidIp => 'Enter a valid IPv4 or IPv6 address';

  @override
  String get selectLanguageTooltip => 'Select language';

  @override
  String get simplifiedChinese => 'Simplified Chinese';

  @override
  String get traditionalChineseTaiwan => 'Traditional Chinese (Taiwan)';

  @override
  String get traditionalChineseHongKong => 'Traditional Chinese (Hong Kong)';

  @override
  String get englishLanguage => 'English';

  @override
  String get recommend => 'Recommended';

  @override
  String get mine => 'Mine';

  @override
  String get anime => 'Anime';

  @override
  String get community => 'Community';

  @override
  String get searchAnimeHint => 'Search anime...';

  @override
  String get viewMore => 'View More';

  @override
  String watchedProgress(Object episode, Object progress) {
    return 'Episode $episode $progress';
  }

  @override
  String get popularAnimeTitle => 'Popular Anime';

  @override
  String get fitAuto => 'Contain';

  @override
  String get fitCrop => 'Crop to fill';

  @override
  String get fitStretch => 'Stretch to fill';

  @override
  String get buffering => 'Buffering...';

  @override
  String get loadFailed => 'Failed to load';

  @override
  String get updateAvailable => 'Update available';

  @override
  String get disableAutoUpdate => 'Disable automatic updates';

  @override
  String get updateLater => 'Update later';

  @override
  String get cancelDownload => 'Cancel download';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateDownloadHint =>
      'The package is downloaded from GitHub. Network speeds may be slow in some regions; use a proxy for better performance.';

  @override
  String get downloading => 'Downloading...';

  @override
  String get selectDownloadSource => 'Select a download source:';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkingForUpdates => 'Checking for updates…';

  @override
  String get latestVersion => 'You are using the latest version';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String updateDownloadFailed(Object error) {
    return 'Update download failed: $error';
  }

  @override
  String get downloadCancelled => 'Download cancelled';

  @override
  String get downloadCancelledMessage => 'The download was cancelled';

  @override
  String get downloadComplete => 'Download complete';

  @override
  String get packageDownloaded => 'The package has been downloaded';

  @override
  String get openFailed => 'Failed to open';

  @override
  String openFileManagerFailed(Object error) {
    return 'Unable to open the file manager: $error';
  }

  @override
  String get openPackageFolder => 'Open package folder';

  @override
  String get openSourceLicense => 'Open Source License';

  @override
  String get noLicenseInfo => 'No license information';

  @override
  String get reload => 'Reload';

  @override
  String get todayBroadcast => 'Today\'s Broadcasts';

  @override
  String get animeScheduleTitle => 'Anime Release Schedule';

  @override
  String get back => 'Back';

  @override
  String get monday => 'Mon';

  @override
  String get tuesday => 'Tue';

  @override
  String get wednesday => 'Wed';

  @override
  String get thursday => 'Thu';

  @override
  String get friday => 'Fri';

  @override
  String get saturday => 'Sat';

  @override
  String get sunday => 'Sun';

  @override
  String releaseCount(Object count) {
    return '$count releases';
  }

  @override
  String noUpdatesOnWeekday(Object weekday) {
    return 'No anime updates on $weekday';
  }

  @override
  String get animeCount => 'Anime count';

  @override
  String get totalWatchers => 'Total viewers';

  @override
  String get communityOnlineTitle => 'Community Online';

  @override
  String get communityOnlineSubtitle => 'Gather because we love anime · Watch with fellow fans';

  @override
  String get communityOnlineVersionNotice => 'Only users on version 2.6.0+ are shown as online';

  @override
  String get communityConnectionConnected => 'Connected · Live updates';

  @override
  String get communityConnectionConnecting => 'Connecting';

  @override
  String get communityConnectionReconnecting => 'Reconnecting';

  @override
  String get communityConnectionError => 'Connection failed';

  @override
  String get communityConnectionDisconnected => 'Not connected';

  @override
  String get communityConnectionRetry => 'Retry connection';

  @override
  String get watchingAnimeTitle => 'Currently Watching';

  @override
  String watchingAnimeSummary(Object count, Object viewers) {
    return '$count titles · $viewers watching';
  }

  @override
  String communityOnlineSummary(Object total, Object anonymous, Object loggedIn) {
    return '$total online · $anonymous anonymous · $loggedIn logged in';
  }

  @override
  String get totalOnlineUsers => 'Total';

  @override
  String get anonymousUsers => 'Anonymous';

  @override
  String get loggedInUsers => 'Logged in';

  @override
  String watchingPeople(Object count) {
    return '$count watching';
  }

  @override
  String get noUsersWatchingAnime => 'No users are watching anime right now';

  @override
  String get averageRating => 'Average rating';

  @override
  String calendarSummary(Object weekday, Object releases, Object viewers) {
    return '$releases releases on $weekday, $viewers viewers';
  }

  @override
  String get noUpdatesToday => 'No anime updates today';

  @override
  String get forumUnderConstruction => 'Under construction...';

  @override
  String get rankingTitle => 'Ranking';

  @override
  String get allYears => 'All years';

  @override
  String get allMonths => 'All months';

  @override
  String get all => 'All';

  @override
  String yearSuffix(Object year) {
    return '$year';
  }

  @override
  String monthSuffix(Object month) {
    return 'Month $month';
  }

  @override
  String get sortRank => 'Rank';

  @override
  String get sortTrends => 'Trending';

  @override
  String get sortDate => 'Date';

  @override
  String get filter => 'Filter';

  @override
  String get resetFilters => 'Reset';

  @override
  String get filterWallpapers => 'Filter wallpapers';

  @override
  String get sortLabel => 'Sort by';

  @override
  String get wallpaperKeywordHint => 'Enter anime keywords';

  @override
  String get rankingEnd => 'End of list';

  @override
  String rankingLoadFailed(Object error) {
    return 'Failed to load: $error';
  }

  @override
  String get retry => 'Retry';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get detailsTitle => 'Details';

  @override
  String get charactersTitle => 'Characters';

  @override
  String get charactersLoadFailed => 'Failed to load character information';

  @override
  String get noCharacters => 'No character information';

  @override
  String get characterWorks => 'Works';

  @override
  String get backToTop => 'Back to top';

  @override
  String get noComments => 'No comments';

  @override
  String get characterWorksLoadFailed => 'Failed to load works';

  @override
  String get noCharacterWorks => 'No works';

  @override
  String get viewDetails => 'View details';

  @override
  String get producersTitle => 'Producers';

  @override
  String get relatedTitle => 'Related entries';

  @override
  String get commentsTitle => 'Comments';

  @override
  String episodeCount(Object count) {
    return '$count episodes';
  }

  @override
  String get confirmAllWatched => 'Mark all as watched?';

  @override
  String get confirmAllWatchedMessage => 'Mark all episodes of this anime as watched?';

  @override
  String get markAllWatchedSuccess => 'All episodes marked as watched';

  @override
  String loadedEpisodes(Object count) {
    return '$count episodes loaded';
  }

  @override
  String get allWatched => 'All watched';

  @override
  String yourRating(Object rating) {
    return 'Your rating: $rating';
  }

  @override
  String ratingCount(Object count) {
    return '($count) ratings';
  }

  @override
  String collectionCount(Object count) {
    return '$count collected/';
  }

  @override
  String watchingCount(Object count) {
    return '$count watching/';
  }

  @override
  String droppedCount(Object count) {
    return '$count dropped';
  }

  @override
  String get pleaseLogin => 'Please log in';

  @override
  String get loginBeforeDanmaku => 'Please log in before sending danmaku';

  @override
  String get tip => 'Tip';

  @override
  String get danmakuSent => 'Danmaku sent successfully';

  @override
  String get danmakuUnsupported => 'Sending danmaku is not supported in the current state';

  @override
  String get episodeSelection => 'Episodes';

  @override
  String get subjectStillsTitle => 'Preview images';

  @override
  String get switchToList => 'Switch to list';

  @override
  String get switchToGrid => 'Switch to grid';

  @override
  String get fetchingEpisodes => 'Loading episodes...';

  @override
  String get episodeLoadFailed => 'Failed to load episodes';

  @override
  String get noEpisodeData => 'No episode data';

  @override
  String get updatedProgress => 'Watch progress updated';

  @override
  String get updateFailed => 'Update failed';

  @override
  String commentCount(Object count) {
    return 'Comments $count';
  }

  @override
  String get commentLoadFailed => 'Failed to load comments';

  @override
  String get defaultSort => 'Default';

  @override
  String get commentsAction => 'Comments';

  @override
  String get danmakuSource => 'Danmaku sources:';

  @override
  String totalDanmaku(Object count) {
    return '$count danmaku loaded';
  }

  @override
  String get switchDanmaku => 'Switch danmaku';

  @override
  String get enterTitle => 'Enter title';

  @override
  String get searchResults => 'Search results:';

  @override
  String get cancel => 'Cancel';

  @override
  String get submit => 'Submit';

  @override
  String get noDanmakuEpisodes => 'No danmaku episodes';

  @override
  String get close => 'Close';

  @override
  String get videoSource => 'Video source';

  @override
  String get autoSelectingResource => 'Selecting resource automatically';

  @override
  String get switchSource => 'Switch source';

  @override
  String get chooseLocalVideo => 'Choose local video';

  @override
  String get preparingLocalVideo => 'Preparing local video';

  @override
  String get localVideoSource => 'Local video';

  @override
  String get videoSourceResolving => 'Resolving video source…';

  @override
  String get videoSourceReady => 'Video source ready. Preparing playback…';

  @override
  String get openingLocalVideo => 'Opening local video…';

  @override
  String get videoSourceResolutionTimedOut => 'Resolving the video source timed out. Try again.';

  @override
  String get videoSourceResolutionFailed =>
      'Couldn\'t resolve the video source. Try switching sources.';

  @override
  String get localVideoNoTrack => 'This file has no playable video track. Choose a video file.';

  @override
  String get localVideoValidationTimedOut =>
      'Checking the video timed out. The file may be damaged or use an unsupported format or codec. Try again or switch player kernels.';

  @override
  String get localVideoOpenFailed =>
      'Couldn\'t open the local video. The file may be unreadable, damaged, or unsupported by the current player kernel. Choose another file or switch kernels.';

  @override
  String get localVideoPlaybackFailed =>
      'Couldn\'t play the local video. Choose another file or switch player kernels.';

  @override
  String get onlineVideoPlaybackFailed => 'Playback failed. Try switching sources.';

  @override
  String get sourceActions => 'Source actions';

  @override
  String get openPlaybackPage => 'Open playback page in browser';

  @override
  String get copySourceLink => 'Copy source link';

  @override
  String get copied => 'Copied';

  @override
  String get sourceLinkCopied => 'Source link copied';

  @override
  String lineLabel(Object line) {
    return 'Line: $line';
  }

  @override
  String get recommendationsTitle => 'Recommended';

  @override
  String get recommendationAd => 'Ad';

  @override
  String get recommendationLoadFailed => 'Failed to load recommendations';

  @override
  String get videoSettingsTitle => 'Video settings';

  @override
  String get playbackInfoTitle => 'Playback information';

  @override
  String get playbackInfoStatus => 'Status';

  @override
  String get playbackInfoMediaTitle => 'Title';

  @override
  String get playbackInfoEpisode => 'Episode';

  @override
  String get playbackInfoVideoUrl => 'Video URL';

  @override
  String get playbackInfoUserAgent => 'User-Agent';

  @override
  String get playbackInfoProgress => 'Progress';

  @override
  String get playbackInfoResolution => 'Resolution';

  @override
  String get playbackInfoFrameRate => 'Frame rate';

  @override
  String get playbackInfoVideoCodec => 'Video codec';

  @override
  String get playbackInfoVideoBitrate => 'Video bitrate';

  @override
  String get playbackInfoAudioCodec => 'Audio codec';

  @override
  String get playbackInfoAudioBitrate => 'Audio bitrate';

  @override
  String get playbackInfoAudioFormat => 'Audio format';

  @override
  String get playbackInfoInputRate => 'Input rate';

  @override
  String get playbackInfoIdle => 'Idle';

  @override
  String get playbackInfoPlaying => 'Playing';

  @override
  String get paused => 'Paused';

  @override
  String get playbackInfoCompleted => 'Completed';

  @override
  String get playbackInfoSwitchingKernel => 'Switching kernel';

  @override
  String get playbackInfoSoftwareDecoding => 'Software decoding';

  @override
  String get scheduledOff => 'Scheduled stop';

  @override
  String minutesUnit(Object count) {
    return '$count min';
  }

  @override
  String hoursUnit(Object count) {
    return '$count hr';
  }

  @override
  String hoursMinutesUnit(Object hours, Object minutes) {
    return '$hours hr $minutes min';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get moreSettingsBuilding => 'More settings are under construction...';

  @override
  String get lockPlayerControls => 'Lock player controls';

  @override
  String get unlockPlayerControls => 'Unlock player controls';

  @override
  String get exitFullscreen => 'Exit fullscreen';

  @override
  String skipSeconds(Object seconds) {
    return 'Skip $seconds seconds';
  }

  @override
  String get settings => 'Settings';

  @override
  String get turnOffDanmaku => 'Turn off danmaku';

  @override
  String get turnOnDanmaku => 'Turn on danmaku';

  @override
  String get danmakuSettings => 'Danmaku settings';

  @override
  String get loginToSendDanmaku => 'Log in to send danmaku';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get nextEpisode => 'Next episode';

  @override
  String get playbackRate => 'Speed';

  @override
  String get sendDanmakuHint => 'Send danmaku...';

  @override
  String waitToSendDanmaku(Object seconds) {
    return 'Please wait $seconds seconds before sending…';
  }

  @override
  String get collectionPlanToWatch => 'Plan to watch';

  @override
  String get collectionWatched => 'Watched';

  @override
  String get collectionWatching => 'Watching';

  @override
  String get collectionOnHold => 'On hold';

  @override
  String get collectionAbandoned => 'Abandoned';

  @override
  String get cancelCollection => 'Remove from collection';

  @override
  String get searchCollection => 'Search collection';

  @override
  String get filterCollection => 'Filter collections';

  @override
  String get collectionSortWatch => 'Recently watched';

  @override
  String get collectionKeywordHint => 'Enter collection keywords';

  @override
  String get search => 'Search';

  @override
  String get imageSearch => 'Image search';

  @override
  String get switchToUploadImage => 'Switch to image upload';

  @override
  String get switchToImageUrl => 'Switch to image URL';

  @override
  String get searching => 'Searching...';

  @override
  String get startSearch => 'Start search';

  @override
  String get tapToSelectImage => 'Tap to select an image';

  @override
  String get supportedImageFormats => 'JPG, PNG, and WEBP supported';

  @override
  String get imagePreviewFailed => 'Image preview failed';

  @override
  String get imageSelected => 'Image selected';

  @override
  String get tapToReselectImage => 'Tap to select another image';

  @override
  String get reselect => 'Select again';

  @override
  String get enterImageUrl => 'Enter an image URL';

  @override
  String get clear => 'Clear';

  @override
  String get enterImageUrlToPreview => 'Enter an image URL to preview';

  @override
  String get imageLoadFailed => 'Failed to load image';

  @override
  String get checkImageUrl => 'Check whether the URL is valid';

  @override
  String get recognizingImage => 'Recognizing image';

  @override
  String get matchingAnimeFromImage => 'Please wait while anime information is matched';

  @override
  String get imageSearchResultPlaceholder => 'Search results will appear here';

  @override
  String get noImageSearchResults => 'No search results found';

  @override
  String get startImageSearchHint => 'Select an image or enter an image URL to search';

  @override
  String get recognitionResults => 'Recognition results';

  @override
  String get originalAspectRatioTip =>
      'Only screenshots with the original aspect ratio are supported';

  @override
  String get clearScreenshotTip => 'Use a clear screenshot without heavy compression or watermarks';

  @override
  String get searchEnginePoweredBy => 'Powered by ';

  @override
  String get providesSupport => '';

  @override
  String get searchAnimeByImage => 'Search anime by image';

  @override
  String get searchSuggestions => 'Search suggestions';

  @override
  String searchResultCount(Object count) {
    return '$count results found';
  }

  @override
  String get enterKeywordToSearch => 'Enter a keyword to search';

  @override
  String get searchHistory => 'Search history';

  @override
  String get clearAll => 'Clear all';

  @override
  String get delete => 'Delete';

  @override
  String get refreshFailedRetry => 'Refresh failed, please try again later';

  @override
  String get noData => 'No data';

  @override
  String get noMore => 'No more';

  @override
  String get loginToCollect => 'Log in to collect';

  @override
  String get collectionLoadFailed => 'Failed to load, please try again later';

  @override
  String get collectionLoadMoreFailed => 'Failed to load more, please try again later';

  @override
  String get moreMenu => 'More menu';

  @override
  String get profileLoadFailed => 'Failed to load user profile';

  @override
  String get profileExpired => 'User profile is no longer valid';

  @override
  String get noUserProfile => 'No user profile';

  @override
  String get confirmLogout => 'Confirm logout';

  @override
  String get logoutConfirmation => 'Are you sure you want to log out?';

  @override
  String get logout => 'Log out';

  @override
  String get playbackHistory => 'Playback history';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get refreshCurrentTab => 'Refresh current tab';

  @override
  String get showUserInfo => 'Show user info';

  @override
  String get hideUserInfo => 'Hide user info';

  @override
  String joinedDate(Object date) {
    return 'Joined $date';
  }

  @override
  String get userInfoSettings => 'User info';

  @override
  String get accountSettings => 'Account settings';

  @override
  String get appAppearance => 'App and appearance';

  @override
  String get themeStyle => 'Theme';

  @override
  String get playbackResources => 'Playback resources';

  @override
  String get sourceManagement => 'Source management';

  @override
  String get playerSettings => 'Player settings';

  @override
  String get playerShortcuts => 'Player shortcuts';

  @override
  String get playerShortcutsDescription =>
      'Use these keyboard shortcuts to control the player on the playback page.';

  @override
  String get playerShortcutPlayPause => 'Play / pause';

  @override
  String get playerShortcutSeekBackward => 'Seek backward';

  @override
  String get playerShortcutSeekForward => 'Seek forward';

  @override
  String playerShortcutSeekSeconds(int seconds) {
    return '$seconds seconds per step';
  }

  @override
  String get playerShortcutSpeedUp => 'Increase playback speed';

  @override
  String get playerShortcutSpeedDown => 'Decrease playback speed';

  @override
  String get playerShortcutResetSpeed => 'Reset to 1× speed';

  @override
  String get playerShortcutSpeedStep => 'Playback speed step';

  @override
  String playerShortcutSpeedStepValue(String step) {
    return '$step× per step';
  }

  @override
  String playerShortcutSeekSecondsRange(int min, int max) {
    return 'Enter a whole number from $min to $max seconds';
  }

  @override
  String get playerShortcutVolumeUp => 'Increase volume';

  @override
  String get playerShortcutVolumeDown => 'Decrease volume';

  @override
  String get playerShortcutPressKey => 'Press a key';

  @override
  String get playerShortcutConflict => 'That key is already assigned to another action';

  @override
  String get playerShortcutEnterFullscreen => 'Enter fullscreen';

  @override
  String get playerShortcutScreenshot => 'Screenshot';

  @override
  String get playerShortcutToggleDanmaku => 'Toggle danmaku';

  @override
  String get playerShortcutLongPressFastForward => 'Long-press fast-forward';

  @override
  String get playbackSettings => 'Playback settings';

  @override
  String get otherSettings => 'Other';

  @override
  String get about => 'About';

  @override
  String get projectUpdates => 'Update information';

  @override
  String get projectWebsite => 'Project website';

  @override
  String get websiteWindowOpened => 'The website is open in a separate window';

  @override
  String get openWebsiteWindow => 'Open website window';

  @override
  String get projectUpdatesLoadFailed => 'Failed to load update information';

  @override
  String get errorLogs => 'Error Logs';

  @override
  String get errorLogsEmpty => 'No logs yet';

  @override
  String get errorLogsLoadFailed => 'Failed to load logs';

  @override
  String get errorLogsClear => 'Clear logs';

  @override
  String get errorLogsClearConfirmation => 'Are you sure you want to clear logs?';

  @override
  String get errorLogsCopy => 'Copy logs';

  @override
  String get errorLogsCopied => 'Copied to clipboard';

  @override
  String get errorLogsCleared => 'Logs cleared';

  @override
  String get errorLogsClearFailed => 'Failed to clear logs';

  @override
  String get errorLogsCopyFailed => 'Failed to copy logs';

  @override
  String get errorLogsAnalyze => 'Analyze log file';

  @override
  String get errorLogsOpen => 'Open log file';

  @override
  String get errorLogsOpenFailed => 'Failed to open log file';

  @override
  String get errorLogsShareFailed => 'Failed to share log file';

  @override
  String get themeMode => 'Theme mode';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get darkModeSubtitle => 'Easy on the eyes';

  @override
  String get lightMode => 'Light mode';

  @override
  String get lightModeSubtitle => 'Bright and clean';

  @override
  String get followSystem => 'Follow system';

  @override
  String get autoAdapt => 'Adapt automatically';

  @override
  String get themeColor => 'Theme color';

  @override
  String get fontStyle => 'Font style';

  @override
  String get customAppFont => 'Customize app font';

  @override
  String get customDanmakuFont => 'Custom danmaku font';

  @override
  String get followAppFont => 'Use app font';

  @override
  String get autoNextEpisode => 'Auto-play next episode';

  @override
  String get autoNextEpisodeSubtitle =>
      'Automatically switch to the next episode when playback finishes';

  @override
  String get adBlocker => 'Ad blocking';

  @override
  String get adBlockerSubtitle => 'Filter inserted ad clips in videos';

  @override
  String get skipDuration => 'Skip duration (seconds)';

  @override
  String get skipDurationSubtitle => 'Used to skip video OP/ED';

  @override
  String get seconds => 'sec';

  @override
  String get playbackProgress => 'Playback progress';

  @override
  String get saveEpisodeProgress => 'Save episode progress';

  @override
  String get saveEpisodeProgressSubtitle =>
      'Save progress automatically at 90%, then start the next unwatched episode';

  @override
  String get showMiniProgressBar => 'Show mini progress bar';

  @override
  String get showMiniProgressBarSubtitle =>
      'Show playback progress along the bottom when player controls are hidden';

  @override
  String get playbackControl => 'Playback controls';

  @override
  String get longPressFastForwardSpeed => 'Long-press fast-forward speed';

  @override
  String get danmakuDisplayType => 'Danmaku display type';

  @override
  String get danmakuChineseConversion => 'Chinese conversion';

  @override
  String get danmakuFaceAnalysis => 'Danmaku avoidance';

  @override
  String get danmakuFaceModelDownload => 'Download model';

  @override
  String get inUse => 'In use';

  @override
  String get danmakuFaceModelSelect => 'Use this model';

  @override
  String get danmakuModelApiUnknown => 'The model API version could not be verified';

  @override
  String get danmakuModelApiUnsupported => 'This model version requires a newer app';

  @override
  String get danmakuFaceModelDeleteConfirmation => 'Delete this downloaded model?';

  @override
  String get off => 'Off';

  @override
  String get danmakuChineseToTraditional => 'Simplified to traditional';

  @override
  String get danmakuChineseToSimplified => 'Traditional to simplified';

  @override
  String get scrollingDanmaku => 'Scrolling danmaku';

  @override
  String get topDanmaku => 'Top danmaku';

  @override
  String get bottomDanmaku => 'Bottom danmaku';

  @override
  String get danmakuSourcePlatform => 'Danmaku source platforms';

  @override
  String get danmakuStyle => 'Danmaku style';

  @override
  String get danmakuColor => 'Danmaku color';

  @override
  String get showBorder => 'Show border';

  @override
  String get fontStroke => 'Font stroke';

  @override
  String get showColor => 'Show color';

  @override
  String get massiveMode => 'Dense mode';

  @override
  String get danmakuSpeedTitle => 'Danmaku speed';

  @override
  String danmakuSpeed(Object percent) {
    return 'Speed: $percent%';
  }

  @override
  String get opacity => 'Opacity';

  @override
  String get fontSize => 'Font size';

  @override
  String get fontWeight => 'Font weight';

  @override
  String get displayArea => 'Display area';

  @override
  String get logoutSuccess => 'Logged out';

  @override
  String get openAuthorizationFailed => 'Failed to open authorization page';

  @override
  String get loginStateLoadFailed => 'Failed to load login status';

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String get loginToManageAccount => 'Log in to manage your account and bind a Bangumi account';

  @override
  String get login => 'Log in';

  @override
  String get error => 'Error';

  @override
  String get moreActions => 'More actions';

  @override
  String get unableOpenLink => 'Unable to open link';

  @override
  String get websiteLinkCopied => 'Website link copied to clipboard';

  @override
  String saveImageFailed(Object error) {
    return 'Failed to save image: $error';
  }

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get downloadCover => 'Download cover';

  @override
  String get copyWebsite => 'Copy website link';

  @override
  String get loginSuccess => 'Logged in successfully';

  @override
  String get welcomeTo => 'Welcome to ';

  @override
  String get loginToManageCollection => 'Log in to manage your collection';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get enterEmail => 'Please enter your email';

  @override
  String get invalidEmail => 'Please enter a valid email';

  @override
  String get enterPassword => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get loggingIn => 'Logging in...';

  @override
  String get bangumiAuthorizeLogin => 'Authorize with Bangumi';

  @override
  String get bangumi => 'Bangumi';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get registerNow => 'Register now';

  @override
  String get authorizeLogin => 'Authorize login';

  @override
  String get registerAccount => 'Register';

  @override
  String get registerSuccess => 'Registered successfully';

  @override
  String get registerTitle => 'Register';

  @override
  String get createAccount => 'Create an account';

  @override
  String get registerSubtitle => 'Join AnimeFlow and sync your anime experience';

  @override
  String get enterGraphicCaptcha => 'Please enter the image captcha first';

  @override
  String get emailCodeSent => 'Verification code sent; check your email';

  @override
  String get invalidEmailFormat => 'Invalid email format';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordLengthRange => 'Password must be 6–30 characters';

  @override
  String get enterConfirmPassword => 'Please enter your password again';

  @override
  String get passwordMismatch => 'The passwords do not match';

  @override
  String get emailVerificationCode => 'Email verification code';

  @override
  String get enterEmailCode => 'Please enter the email verification code';

  @override
  String get emailCodeLength => 'The verification code must contain 6 digits';

  @override
  String get haveAccountBackToLogin => 'Already have an account? Back to log in';

  @override
  String get accountInfo => 'Account information';

  @override
  String get thirdPartyAccounts => 'Third-party accounts';

  @override
  String get accountActions => 'Account actions';

  @override
  String get nicknameUpdated => 'Nickname updated';

  @override
  String get waitingBangumiAuthorization => 'Waiting for Bangumi authorization result...';

  @override
  String get authorizing => 'Authorizing...';

  @override
  String get bound => 'Bound';

  @override
  String get unbound => 'Not bound';

  @override
  String get loading => 'Loading...';

  @override
  String get bindStatusLoadFailed => 'Failed to get binding status';

  @override
  String get bindBangumiHint => 'Link Bangumi to sync collection data in both directions.';

  @override
  String get bindBangumiAccount => 'Bind Bangumi account';

  @override
  String get confirmUnbind => 'Confirm unbinding';

  @override
  String get unbindConfirmation =>
      'Are you sure you want to unbind your Bangumi account? Some features may be affected.';

  @override
  String get confirmUnbindAction => 'Unbind';

  @override
  String get unbind => 'Unbind';

  @override
  String get bangumiBindSuccessHint => 'Bangumi authorization and binding should work normally.';

  @override
  String get bangumiBindFailureHint =>
      'If Bangumi authorization or binding fails, try enabling a VPN or proxy.';

  @override
  String version(Object version) {
    return 'Version $version';
  }

  @override
  String get autoUpdate => 'Automatic updates';

  @override
  String get openSource => 'Open source';

  @override
  String get unableOpenWeb => 'Unable to open webpage';

  @override
  String get deviceUnsupportedWeb => 'Your device may not support this feature';

  @override
  String get thanks => 'Acknowledgements';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get specialThanks => 'Special thanks';

  @override
  String get thanksDescription =>
      'Thanks to the excellent open-source projects and technical support that make AnimeFlow better';

  @override
  String get kazumiWebViewSupport => 'WebView support provided by the Kazumi project';

  @override
  String get mediaKitDescription => 'Cross-platform video player with high-quality playback';

  @override
  String get echHttpDescription => 'Provides ECH support to improve image loading';

  @override
  String get canvasDanmakuDescription => 'Danmaku plugin providing smooth danmaku rendering';

  @override
  String get dandanplayDescription => 'Provides rich danmaku sources';

  @override
  String get bangumiDescription => 'Provides anime information and user data synchronization';

  @override
  String get anime4kDescription => 'Super-resolution technology for improved video quality';

  @override
  String get traceMoeDescription => 'Provides anime recognition from images';

  @override
  String get sponsor => 'Sponsor';

  @override
  String get sponsorHeroTitle => 'Support AnimeFlow';

  @override
  String get sponsorHeroDescription =>
      'AnimeFlow is and always will be free, open source, and ad-free. Every bit of support goes toward server and bandwidth costs, ongoing development and maintenance, so this project can go further.';

  @override
  String get sponsorReasonsTitle => 'Where your support goes';

  @override
  String get sponsorReasonsDescription =>
      'Servers & bandwidth: anime data, plugins, and app updates all rely on servers and CDN, and sponsorship helps cover these ongoing costs.\nOngoing development: fixing issues, supporting new platforms, and polishing the player, danmaku, and plugin experience.\nKeeping it clean: no splash ads and we never sell your data — sponsorship is the healthiest way to keep the project running.';

  @override
  String get sponsorMethodsTitle => 'Ways to sponsor';

  @override
  String get sponsorAfdian => 'Afdian';

  @override
  String get sponsorAfdianDescription =>
      'Great for long-term support with monthly sponsorship and your name in the credits.';

  @override
  String get sponsorAlipay => 'Alipay';

  @override
  String get sponsorAlipayDescription => 'Scan or transfer for a one-time tip, quick and easy.';

  @override
  String get sponsorWechat => 'WeChat Tip';

  @override
  String get sponsorWechatDescription => 'Scan to tip any amount you like.';

  @override
  String get sponsorGithub => 'GitHub Sponsors';

  @override
  String get sponsorGithubDescription =>
      'For developers, with monthly sponsorship shown on your profile.';

  @override
  String get sponsorUnavailable => 'This sponsor channel is coming soon';

  @override
  String get sponsorFooterTitle => 'Thank you for every bit of support';

  @override
  String get sponsorFooterDescription =>
      'No matter the amount, thank you for supporting AnimeFlow ❤️ Starring the repo, spreading the word, or reporting issues helps just as much.';

  @override
  String fontRefreshFailed(Object error) {
    return 'Refresh failed: $error';
  }

  @override
  String get refreshFontList => 'Refresh font list';

  @override
  String get localFonts => 'Local fonts';

  @override
  String get importFont => 'Import font';

  @override
  String fontFormats(int limit) {
    return 'Supports TTF, OTF and TTC files up to $limit MiB each';
  }

  @override
  String fontTooLarge(int limit) {
    return 'Font files cannot exceed $limit MiB';
  }

  @override
  String get fontImported => 'Font imported';

  @override
  String get invalidFontFile => 'Choose a valid TTF, OTF or TTC font file';

  @override
  String get fontImportFailed => 'Import failed. Check file access and available storage.';

  @override
  String get fontLibrary => 'Font library';

  @override
  String get currentFont => 'Current font';

  @override
  String get currentFontPreview => 'Current preview';

  @override
  String get onlineFonts => 'Online fonts';

  @override
  String get noDownloadedFonts => 'No downloaded fonts';

  @override
  String get applyFontAction => 'Apply';

  @override
  String get fontMirrorLabel => 'Font download route';

  @override
  String get fontMirrorSubtitle => 'Used for the font list, previews, and downloads';

  @override
  String get fontDelayHint => 'Newly added fonts may take time to appear';

  @override
  String get fontRestartHint => 'Restart the app if the font effect is not fully displayed';

  @override
  String get noOtherFonts => 'No other fonts available';

  @override
  String get downloadedOrphanFonts => 'Downloaded locally (removed remotely)';

  @override
  String get orphanFontDescription =>
      'These fonts are no longer in the remote repository but remain on your device. You can delete or continue using them here.';

  @override
  String get fontListLoadFailed => 'Failed to load font list';

  @override
  String get systemFontSubtitle => 'Use the system default font';

  @override
  String fontAuthorInfo(Object author, Object size) {
    return '$author · $size';
  }

  @override
  String get downloadFont => 'Download font';

  @override
  String get appliedFont => 'Applied, tap to stop using';

  @override
  String get applyFont => 'Tap to apply this font';

  @override
  String get deleteDownloadedFont => 'Delete downloaded font';

  @override
  String get downloadFontFailedRetry => 'Download failed, tap to retry';

  @override
  String get deleteFont => 'Delete font';

  @override
  String deleteSelectedFontConfirmation(Object fontName) {
    return 'Delete the local file for “$fontName” and restore the system font?';
  }

  @override
  String deleteFontConfirmation(Object fontName) {
    return 'Delete the local font file for “$fontName”?';
  }

  @override
  String get previewLoadFailed => 'Failed to load preview';

  @override
  String get fontPreviewHeadline => 'Welcome to AnimeFlow';

  @override
  String get orphanFontAvailable => 'Removed remotely, but the local font can still be used';

  @override
  String get orphanFontMissing =>
      'The local font file is missing; you can clean up this record here';

  @override
  String get confirmDelete => 'Confirm deletion';

  @override
  String deleteSourceConfirmation(Object name) {
    return 'Are you sure you want to delete data source \"$name\"? This action cannot be undone.';
  }

  @override
  String get deleteSuccess => 'Deleted successfully';

  @override
  String get deleteFailed => 'Deletion failed';

  @override
  String sourceDeleted(Object name) {
    return 'Data source \"$name\" was deleted';
  }

  @override
  String sourceDeleteFailed(Object error, Object name) {
    return 'Error deleting data source \"$name\": $error';
  }

  @override
  String get downloadConfig => 'Download configuration';

  @override
  String get addSource => 'Add data source';

  @override
  String get editSource => 'Edit data source';

  @override
  String get saveFailed => 'Save failed';

  @override
  String dataSaveFailed(Object error) {
    return 'Failed to save data: $error';
  }

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get versionNumber => 'Version';

  @override
  String get versionExample => 'For example (1.0.0)';

  @override
  String get sourceName => 'Name';

  @override
  String get sourceNameHint =>
      'Website name. Use a unique name to avoid overwriting another configuration.';

  @override
  String get iconLink => 'Icon URL';

  @override
  String get websiteLink => 'Website URL';

  @override
  String get websiteLinkHint => 'Main website URL; avoid ending with /.';

  @override
  String get searchLink => 'Search URL';

  @override
  String searchLinkHint(Object keyword) {
    return 'Use $keyword as the keyword, for example: https://dm.xifanacg.com/search.html?wd=$keyword';
  }

  @override
  String get searchContentList => 'Search content list';

  @override
  String get searchListName => 'Search list name';

  @override
  String get searchListLink => 'Search list URL';

  @override
  String get lineName => 'Line name';

  @override
  String get episodeList => 'Episode list';

  @override
  String get episode => 'Episode';

  @override
  String get episodeHint => 'Episode URL XPath from the data in the episode list';

  @override
  String get antiCrawlerOptional => 'Anti-crawling / CAPTCHA (optional)';

  @override
  String get enableWebViewCaptcha => 'Enable WebView CAPTCHA handling';

  @override
  String get webViewCaptchaSubtitle =>
      'Use WebView to complete verification and save cookies when a search triggers CAPTCHA';

  @override
  String get captchaType => 'Verification type';

  @override
  String get imageCaptchaManual => 'Image CAPTCHA (manual input)';

  @override
  String get autoClickCaptcha => 'Automatically click verification button';

  @override
  String get captchaImageXPath => 'CAPTCHA image XPath';

  @override
  String get captchaImageXPathHint => 'Locate the CAPTCHA image element in WebView';

  @override
  String get captchaInputXPath => 'CAPTCHA input XPath';

  @override
  String get captchaInputXPathHint => 'The input element for entering the CAPTCHA in WebView';

  @override
  String get submitCaptchaXPath => 'Submit CAPTCHA button XPath';

  @override
  String get verifyButtonXPath => 'Verification button XPath';

  @override
  String get submitCaptchaHint => 'The button to click after entering the CAPTCHA';

  @override
  String get autoClickCaptchaHint =>
      'The verification button to click automatically when detected (such as “I am not a robot”)';

  @override
  String get downloadSuccess => 'Download successful';

  @override
  String pluginDownloaded(Object name) {
    return 'Plugin \"$name\" downloaded';
  }

  @override
  String pluginDownloadFailed(Object name, Object error) {
    return 'Error downloading plugin \"$name\": $error';
  }

  @override
  String get updateSuccess => 'Update successful';

  @override
  String pluginUpdated(Object name, Object version) {
    return 'Plugin \"$name\" updated to version $version';
  }

  @override
  String pluginUpdateFailed(Object name, Object error) {
    return 'Error updating plugin \"$name\": $error';
  }

  @override
  String get sharePlugin => 'Share plugin';

  @override
  String get importPlugin => 'Import plugin';

  @override
  String pluginShareFailed(Object name, Object error) {
    return 'Failed to share plugin \"$name\": $error';
  }

  @override
  String pluginImported(Object name) {
    return 'Plugin \"$name\" imported';
  }

  @override
  String pluginImportFailed(Object error) {
    return 'Failed to import plugin: $error';
  }

  @override
  String get copyPlugin => 'Copy plugin';

  @override
  String get importPluginFile => 'Import plugin from JSON file';

  @override
  String get pastePlugin => 'Import plugin from clipboard';

  @override
  String pluginCopied(Object name) {
    return 'Plugin \"$name\" copied to clipboard';
  }

  @override
  String pluginCopyFailed(Object name, Object error) {
    return 'Failed to copy plugin \"$name\": $error';
  }

  @override
  String get downloadSources => 'Download data sources';

  @override
  String get downloadSourcesSubtitle =>
      'Data sources are downloaded from GitHub. Check your network and pull to refresh.';

  @override
  String get useMirror => 'Use mirror';

  @override
  String get useMirrorSubtitle =>
      'Enable this when GitHub cannot be accessed directly to fetch the plugin list through a mirror.';

  @override
  String get noDataRefresh => 'No data found, please refresh';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get updating => 'Updating…';

  @override
  String get update => 'Update';

  @override
  String pluginVersionDate(Object version, Object date) {
    return 'Version: $version - $date';
  }

  @override
  String get collectionSyncTitle => 'Collection Sync';

  @override
  String get collectionSyncDescription =>
      'Collections are synced both ways between AnimeFlow and Bangumi.';

  @override
  String get collectionSyncHint =>
      'If your Bangumi and AnimeFlow collections differ, click Sync Bangumi Collection to sync them both ways.';

  @override
  String get collectionSyncStarted => 'Collection sync started';

  @override
  String get syncStartFailed => 'Failed to start sync';

  @override
  String get refreshStatus => 'Refresh status';

  @override
  String get refreshStatusFailed => 'Failed to refresh status';

  @override
  String syncedItems(Object count) {
    return 'Synced $count items';
  }

  @override
  String get syncInProgress => 'Syncing…';

  @override
  String get manualSync => 'Manual sync';

  @override
  String get syncBangumiCollection => 'Sync collections';

  @override
  String get syncStatusLoadFailed => 'Failed to load sync status';

  @override
  String get syncStatusIdle => 'Not synced';

  @override
  String get syncStatusRunning => 'Syncing';

  @override
  String get syncStatusSuccess => 'Sync complete';

  @override
  String get syncStatusFailed => 'Sync failed';

  @override
  String get introduction => 'Introduction';

  @override
  String get collection => 'Collection';

  @override
  String get timeline => 'Timeline';

  @override
  String get userInfoUnavailable => 'Unable to load user information';

  @override
  String get timelineComingSoon => 'Timeline is coming soon';

  @override
  String get statistics => 'Statistics';

  @override
  String get bio => 'Bio';

  @override
  String get location => 'Location';

  @override
  String get website => 'Website';

  @override
  String get mysteriousUser => 'This user is mysterious';

  @override
  String get manualSearchResource => 'Search resources manually';

  @override
  String get searchByAlias => 'Search by alias';

  @override
  String get restoreDefaultSearchKeyword => 'Restore default keyword';

  @override
  String fetchingResource(Object website) {
    return 'Fetching resources from $website';
  }

  @override
  String get reSearchingResource => 'The site is being searched again. Please wait.';

  @override
  String resourceRequestFailed(Object website) {
    return '$website request failed';
  }

  @override
  String resourceNotFoundForSite(Object website) {
    return 'No resources found on $website';
  }

  @override
  String get noPlayableSourceHint =>
      'No playable source was found. Try again later or switch to another site.';

  @override
  String get searchAgain => 'Search again';

  @override
  String get unnamedLine => 'Unnamed line';

  @override
  String get descending => 'Descending';

  @override
  String get ascending => 'Ascending';

  @override
  String get lineFilter => 'Line filter';

  @override
  String get allLines => 'All lines';

  @override
  String currentEpisodeCount(Object count) {
    return 'Current episode ($count)';
  }

  @override
  String allEpisodesCount(Object count) {
    return 'All episodes ($count)';
  }

  @override
  String get noPlayableSourceForEpisode => 'No playable source for the current episode';

  @override
  String get episodeNotInResultsHint =>
      'The selected episode is not in these results. Switch to “All episodes” to choose an episode manually.';

  @override
  String get episodeNoSourceHint => 'No matching source was found for the current episode.';

  @override
  String get noSelectableEpisodes => 'No selectable episodes';

  @override
  String get siteNoEpisodes => 'The site returned no playable episodes.';

  @override
  String videoSourceLoadFailed(Object error) {
    return 'Failed to get video source: $error';
  }

  @override
  String get matchLabel => 'Match:';

  @override
  String get verificationSuccess => 'Verification successful';

  @override
  String get verificationRetrying => 'Searching again, please wait…';

  @override
  String get enterCaptcha => 'Enter the CAPTCHA';

  @override
  String get captchaMayBeWrong => 'The CAPTCHA may be incorrect. Please try again.';

  @override
  String siteRequiresCaptcha(Object website) {
    return '$website requires CAPTCHA verification';
  }

  @override
  String get verify => 'Verify';

  @override
  String siteAutoVerifying(Object website) {
    return '$website is being verified automatically. Please wait';
  }

  @override
  String captchaVerification(Object website) {
    return '$website CAPTCHA verification';
  }

  @override
  String get loadingCaptchaImage => 'Loading CAPTCHA image...';

  @override
  String get imageDecodeFailed => 'Failed to decode image';

  @override
  String episodeNumber(Object episode) {
    return 'Episode $episode';
  }

  @override
  String watchedLabel(Object progress) {
    return 'Watched $progress';
  }

  @override
  String playEpisode(Object episode) {
    return 'Play ($episode)';
  }

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String get downloadTasksEmpty => 'No download tasks';

  @override
  String get downloadSelectionTitle => 'Download episodes';

  @override
  String get downloadResources => 'Download resources';

  @override
  String get downloadSettings => 'Download settings';

  @override
  String get downloadLocation => 'Resource download location';

  @override
  String get downloadLocationUnavailable => 'Download location unavailable';

  @override
  String get downloadLocationSelect => 'Choose a download location';

  @override
  String get downloadLocationUnsupported =>
      'This device does not support custom download locations';

  @override
  String get downloadLocationPermissionDenied =>
      'Grant storage access before changing the download location';

  @override
  String get downloadLocationNotWritable =>
      'Cannot write to the selected folder. Choose another download location';

  @override
  String get downloadLocationSelectFailed =>
      'Failed to change the download location. Please try again';

  @override
  String get downloadDirectoryAccessLost =>
      'Download folder access was lost. Select the folder again in Download settings and grant access.';

  @override
  String get downloadDirectoryWriteFailed =>
      'Cannot write to the download folder. Check the storage device, free space and write permissions, or choose another folder in Download settings.';

  @override
  String get downloadDanmaku => 'Download danmaku too';

  @override
  String get downloadDanmakuDescription =>
      'Save local danmaku after the video finishes. Failures will not affect the video.';

  @override
  String get downloadParallelEpisodes => 'Episodes downloaded at the same time';

  @override
  String get downloadParallelEpisodesDescription =>
      'Maximum number of episodes downloading concurrently';

  @override
  String get downloadParallelSegments => 'Segment concurrency';

  @override
  String get downloadParallelSegmentsDescription =>
      'Maximum number of video segments downloaded concurrently for one episode';

  @override
  String get downloadWithDanmaku => 'With danmaku';

  @override
  String get downloadWithoutDanmaku => 'No danmaku';

  @override
  String get expandDownloadEpisodes => 'Expand episodes';

  @override
  String get collapseDownloadEpisodes => 'Collapse episodes';

  @override
  String selectedEpisodesCount(Object count) {
    return '$count selected';
  }

  @override
  String get startDownload => 'Start download';

  @override
  String get resumeDownload => 'Resume download';

  @override
  String get deleteDownloadTask => 'Delete download task';

  @override
  String deleteDownloadTaskConfirmation(Object episode) {
    return 'Delete the downloaded resource for “$episode”?';
  }

  @override
  String downloadTaskProgress(Object completed, Object total) {
    return '$completed/$total completed';
  }

  @override
  String get queued => 'Queued';

  @override
  String get downloadResolving => 'Resolving';

  @override
  String get downloadDownloadingStatus => 'Downloading';

  @override
  String get downloadCompletedStatus => 'Completed';

  @override
  String get downloadFailedStatus => 'Failed';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get newPassword => 'New password';

  @override
  String get backToLogin => 'Back to login';

  @override
  String get resetPasswordDescription =>
      'Reset your login password with an email verification code. Each email can be reset once per day.';

  @override
  String get passwordResetSuccess =>
      'Password reset successfully. Please log in with your new password.';

  @override
  String get enterNewPassword => 'Please enter a new password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get enterConfirmNewPassword => 'Please enter the new password again';

  @override
  String get sendEmailCode => 'Send verification code';

  @override
  String get enterGraphicCaptchaCode => 'Enter the 6-digit CAPTCHA';

  @override
  String get downloadNotificationTitle => 'AnimeFlow downloads';

  @override
  String downloadNotificationStatus(Object active, Object completed, Object total, Object speed) {
    return '$active active - $completed/$total - $speed';
  }

  @override
  String get downloadPauseAll => 'Pause all';

  @override
  String downloadSizeProgress(Object downloaded, Object total) {
    return '$downloaded / $total';
  }

  @override
  String get playerKernel => 'Player kernel';

  @override
  String get selectPlayerKernel => 'Select player kernel';

  @override
  String get playerKernelTroubleshootingHint =>
      'If playback fails or crashes, try switching to another player kernel.';

  @override
  String get playerKernelSwitchFailed => 'Failed to switch player kernel';

  @override
  String get playerKernelMpv => 'Mpv';

  @override
  String get playerKernelMdk => 'MDK';

  @override
  String get hardwareDecoding => 'Hardware decoding';

  @override
  String get hardwareDecodingHint =>
      'Prefer hardware decoding; changing this reloads the current video.';

  @override
  String get hardwareDecodingFailed => 'Failed to change decoding mode';

  @override
  String get danmakuWaitingForVideo => 'Waiting for video to finish loading...';

  @override
  String get danmakuLoading => 'Loading danmaku…';

  @override
  String get danmakuSwitching => 'Switching danmaku…';

  @override
  String get collectionSaved => 'Collection saved';

  @override
  String get collectionSavedLocally => 'Collection saved, but not synced to Bangumi yet';

  @override
  String get collectionSavedPending =>
      'Collection saved; waiting to sync to Bangumi. The server will retry automatically.';

  @override
  String get collectionSavedAuthRequired =>
      'Collection saved, but not synced to Bangumi. Reauthorize Bangumi and try again.';

  @override
  String get collectionSavedConflict =>
      'Collection saved, but it conflicts with Bangumi. Automatic sync is paused.';

  @override
  String get collectionSavedSynced => 'Collection saved and synced to Bangumi';

  @override
  String get collectionSelectType => 'Choose a collection category';

  @override
  String get syncConflictsTitle => 'Resolve collection conflicts';

  @override
  String syncPendingSummary(int conflicts, int failed) {
    return 'Collection sync: $conflicts conflicts, $failed failed';
  }

  @override
  String syncConflictSides(String local, String remote) {
    return 'AnimeFlow: $local · Bangumi: $remote';
  }

  @override
  String get syncUseLocal => 'Use AnimeFlow for loaded items';

  @override
  String get syncUseRemote => 'Use Bangumi for loaded items';

  @override
  String syncSubmitSelected(int count) {
    return 'Submit $count selected';
  }

  @override
  String get syncLoadMore => 'Load more conflicts';

  @override
  String get syncNoConflicts => 'No conflicts awaiting a choice';

  @override
  String get syncAccepted =>
      'Choices received and queued for processing. You can close this window and check the result later.';

  @override
  String get syncResolveFailed =>
      'Some choices may have been received. Refresh to check; changed items need a new choice.';

  @override
  String get syncRefreshRequired => 'Refresh to continue';

  @override
  String get syncWaitingConflict => 'Awaiting conflict resolution';

  @override
  String get syncPartialFailed => 'Partially failed';

  @override
  String get syncCancelled => 'Cancelled';

  @override
  String get syncUnknown => 'Unknown status; refresh';

  @override
  String get syncRetryMessage =>
      'Sync temporarily failed. The server will retry and continue checking conflicts.';

  @override
  String get syncBindingChanged =>
      'Your account or Bangumi binding changed. Close and reopen this window.';

  @override
  String get syncOpenConflicts => 'Resolve conflicts';

  @override
  String syncSubject(int id) {
    return 'Subject $id';
  }

  @override
  String get sectionBasic => 'Basic info';

  @override
  String get sectionSearch => 'Search settings';

  @override
  String get sectionChapter => 'Episode settings';

  @override
  String get searchModeLabel => 'Search mode';

  @override
  String get chapterModeLabel => 'Episode mode';

  @override
  String get requestMethod => 'HTTP method';

  @override
  String get requestUrl => 'Request URL';

  @override
  String get requestHeaders => 'Headers (JSON)';

  @override
  String get requestQuery => 'Query params (JSON)';

  @override
  String get requestBodyType => 'Body type';

  @override
  String get requestBody => 'Body (JSON)';

  @override
  String get bodyTypeNone => 'None';

  @override
  String get bodyTypeJson => 'JSON';

  @override
  String get bodyTypeForm => 'Form';

  @override
  String get apiListPath => 'Result list JSONPath';

  @override
  String get apiNamePath => 'Name JSONPath';

  @override
  String get apiSourcePath => 'Link JSONPath';

  @override
  String get chapterFormat => 'Response format';

  @override
  String get chapterFormatNested => 'Nested';

  @override
  String get chapterFormatDelimited => 'Delimited string';

  @override
  String get apiRoadsPath => 'Line list JSONPath';

  @override
  String get apiRoadNamePath => 'Line name JSONPath';

  @override
  String get apiEpisodesPath => 'Episode list JSONPath';

  @override
  String get apiEpisodeNamePath => 'Episode name JSONPath';

  @override
  String get apiEpisodeUrlPath => 'Episode URL JSONPath';

  @override
  String get apiRoadNamesPath => 'Line names JSONPath';

  @override
  String get apiRoadEpisodesPath => 'Episodes field JSONPath';

  @override
  String get apiRoadSeparator => 'Line separator';

  @override
  String get apiEpisodeSeparator => 'Episode separator';

  @override
  String get apiFieldSeparator => 'Field separator';

  @override
  String get sectionPlayback => 'Playback configuration';

  @override
  String get playbackModeLabel => 'Playback mode';

  @override
  String get playbackUrlPath => 'Media URL JSONPath';

  @override
  String get playbackRoadVariables => 'Line variables (JSON)';

  @override
  String get playbackEpisodeVariables => 'Episode variables (JSON)';

  @override
  String get apiVariables => 'Variables (JSON)';

  @override
  String get apiEpisodePage => 'Use episode page template';

  @override
  String get apiEpisodePageUrl => 'Episode page URL template';

  @override
  String get apiEpisodePageQuery => 'Episode page query (JSON)';

  @override
  String get captchaDetectType => 'Challenge detection';

  @override
  String get captchaDetectValue => 'Challenge detection value';

  @override
  String get captchaPageUrl => 'Challenge page URL';

  @override
  String get captchaDetectText => 'Text';

  @override
  String get captchaDetectRegex => 'Regex';

  @override
  String get invalidJsonFormat => 'Invalid JSON';

  @override
  String pluginRequiresNewerClient(Object name) {
    return 'Plugin \"$name\" requires a newer version of AnimeFlow';
  }

  @override
  String get pluginNeedsNewerClient => 'Needs newer client';

  @override
  String get voiceActorsTitle => 'Voice actors';

  @override
  String get noVoiceActors => 'No voice actor information available';

  @override
  String voiceActorCareers(String careers) {
    return 'Careers: $careers';
  }

  @override
  String get voiceActorCareerSeiyu => 'Voice actor';

  @override
  String get voiceActorCareerActor => 'Actor';

  @override
  String get voiceActorCareerArtist => 'Artist';

  @override
  String get clearImageCache => 'Clear image cache';

  @override
  String get clearImageCacheTitle => 'Clear image cache?';

  @override
  String get clearImageCacheDescription =>
      'Images will be downloaded again the next time they load. Videos, history, and settings will be kept.';

  @override
  String get imageCacheCalculating => 'Calculating…';

  @override
  String get imageCacheClearing => 'Clearing…';

  @override
  String get imageCacheSizeFailed => 'Could not calculate cache size. Please retry.';

  @override
  String get imageCacheCleared => 'Image cache cleared';

  @override
  String get imageCacheClearFailed => 'Could not clear image cache. Please try again.';

  @override
  String get popularAnimeUpdateAvailable => 'New popular anime rankings available · Tap to refresh';

  @override
  String get cacheUsageTitle => 'Total cache size';

  @override
  String get imageCacheLabel => 'Images';

  @override
  String get animeInfoCacheLabel => 'Subject details';

  @override
  String get userDataCacheLabel => 'User data';

  @override
  String get cacheSelectAll => 'Select all';

  @override
  String get cacheDeselectAll => 'Deselect all';

  @override
  String get cacheSelectedSize => 'Selected cache';

  @override
  String get clearSelectedCache => 'Clear selected';

  @override
  String get clearSelectedCacheTitle => 'Clear selected cache?';

  @override
  String get clearSelectedCacheDescription =>
      'Cached content will reload when needed. Downloaded videos, watch history, and settings will be kept.';

  @override
  String get selectedCacheCleared => 'Selected cache cleared';

  @override
  String get selectedCacheClearFailed => 'Some cache could not be cleared. Please retry.';

  @override
  String get rulesMirrorLabel => 'Rule download route';

  @override
  String get rulesMirrorSubtitle => 'Used for rule lists, downloads and updates';

  @override
  String get updateDownloadRoute => 'Download route';

  @override
  String get updateDownloadRouteHint => 'You can choose a download route below.';

  @override
  String get updatesHeroTitle => 'Every update makes\nthe experience better.';

  @override
  String get updatesHeroSubtitle => 'Explore AnimeFlow releases and improvements';

  @override
  String get latest => 'Latest';

  @override
  String get updatesHistory => 'Previous releases';

  @override
  String get updatesScrollHint => 'Scroll to see more';

  @override
  String get updatesErrorTitle => 'Unable to load updates';

  @override
  String get updatesErrorHint => 'Check your connection and try again';

  @override
  String get updatesEmptyTitle => 'No releases yet';

  @override
  String get updatesEmptyHint => 'New release notes will appear here';

  @override
  String get updatesNoNotes => 'No release notes';

  @override
  String get updatesViewGithub => 'View on GitHub';

  @override
  String get introWelcome => 'Your next episode awaits';

  @override
  String get introAbout =>
      'Find new releases on the weekly calendar, track your favorites and pick up where you left off.';

  @override
  String get introStationWelcome => 'Welcome';

  @override
  String get introStationSources => 'Sources';

  @override
  String get introStationAccount => 'Account';

  @override
  String get introWatchlist => 'Watchlist';

  @override
  String get introResume => 'Resume playback';

  @override
  String get introScheduleHint => 'See which shows air today and later this week.';

  @override
  String get introWatchlistHint => 'Save shows you want to watch for later.';

  @override
  String get introResumeHint => 'Open an episode to pick up where you left off.';

  @override
  String get introStart => 'Get started';

  @override
  String get introRules => 'Choose playback sources';

  @override
  String get introRulesBody =>
      'Download a rule to search a site for episodes. You can add more later in Settings.';

  @override
  String get introNoRules => 'No rules installed';

  @override
  String get introNoRulesBody =>
      'Download at least one rule to find episodes to play. You can also add rules later in Settings.';

  @override
  String get introRulesLater => 'Download later';

  @override
  String get introChooseRules => 'Choose a rule';

  @override
  String get introNext => 'Continue';

  @override
  String get introAccount => 'Keep your watchlist in sync';

  @override
  String get introAccountBody =>
      'Sign in to manage your collection across devices. Guests can browse and watch too.';

  @override
  String get introGuest => 'Continue as guest';
}
