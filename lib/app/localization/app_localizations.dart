import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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
/// import 'localization/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(languageCode: 'zh', countryCode: 'HK', scriptCode: 'Hant'),
    Locale.fromSubtags(languageCode: 'zh', countryCode: 'TW', scriptCode: 'Hant')
  ];

  /// No description provided for @introExit.
  ///
  /// In zh_Hans, this message translates to:
  /// **'退出'**
  String get introExit;

  /// No description provided for @upscaleTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'超分辨率'**
  String get upscaleTitle;

  /// No description provided for @upscaleLightweight.
  ///
  /// In zh_Hans, this message translates to:
  /// **'轻量档'**
  String get upscaleLightweight;

  /// No description provided for @upscaleEfficiency.
  ///
  /// In zh_Hans, this message translates to:
  /// **'效率档'**
  String get upscaleEfficiency;

  /// No description provided for @upscaleQuality.
  ///
  /// In zh_Hans, this message translates to:
  /// **'质量档'**
  String get upscaleQuality;

  /// No description provided for @upscaleLowPower.
  ///
  /// In zh_Hans, this message translates to:
  /// **'低功耗'**
  String get upscaleLowPower;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In zh_Hans, this message translates to:
  /// **'再按一次返回键退出应用'**
  String get pressBackAgainToExit;

  /// No description provided for @defaultCollectionCategory.
  ///
  /// In zh_Hans, this message translates to:
  /// **'默认收藏分类'**
  String get defaultCollectionCategory;

  /// No description provided for @defaultCollectionCategoryDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选择打开我的收藏时展示的分类。'**
  String get defaultCollectionCategoryDescription;

  /// No description provided for @pageSettings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'页面设置'**
  String get pageSettings;

  /// No description provided for @startupPage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'启动默认页面'**
  String get startupPage;

  /// No description provided for @startupPageDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选择应用启动时默认展示的页面，下次启动时生效。'**
  String get startupPageDescription;

  /// No description provided for @wallpaperImageSize.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片尺寸'**
  String get wallpaperImageSize;

  /// No description provided for @wallpaperBackdrop.
  ///
  /// In zh_Hans, this message translates to:
  /// **'横向剧照'**
  String get wallpaperBackdrop;

  /// No description provided for @wallpaperPoster.
  ///
  /// In zh_Hans, this message translates to:
  /// **'竖向海报'**
  String get wallpaperPoster;

  /// No description provided for @wallpaperImageCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'共 {count} 张图片'**
  String wallpaperImageCount(int count);

  /// No description provided for @favoriteWallpapers.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏壁纸'**
  String get favoriteWallpapers;

  /// No description provided for @favoriteWallpapersSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'把喜欢的画面，留在这里。'**
  String get favoriteWallpapersSubtitle;

  /// No description provided for @favoriteWallpapersCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{count} 个番剧'**
  String favoriteWallpapersCount(int count);

  /// No description provided for @favoriteWallpapersEmpty.
  ///
  /// In zh_Hans, this message translates to:
  /// **'还没有收藏的壁纸'**
  String get favoriteWallpapersEmpty;

  /// No description provided for @favoriteWallpapersRemoveConfirm.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定取消收藏「{name}」吗？'**
  String favoriteWallpapersRemoveConfirm(String name);

  /// No description provided for @favoriteWallpapersEmptyHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'在壁纸详情中收藏喜欢的画面'**
  String get favoriteWallpapersEmptyHint;

  /// No description provided for @favoriteWallpapersExplore.
  ///
  /// In zh_Hans, this message translates to:
  /// **'去发现'**
  String get favoriteWallpapersExplore;

  /// No description provided for @favoriteWallpapersLoadMore.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载更多'**
  String get favoriteWallpapersLoadMore;

  /// No description provided for @wallpaperDownload.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载壁纸'**
  String get wallpaperDownload;

  /// No description provided for @wallpaperShare.
  ///
  /// In zh_Hans, this message translates to:
  /// **'分享'**
  String get wallpaperShare;

  /// No description provided for @wallpaperCopyLink.
  ///
  /// In zh_Hans, this message translates to:
  /// **'复制链接'**
  String get wallpaperCopyLink;

  /// No description provided for @wallpaperMore.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更多壁纸'**
  String get wallpaperMore;

  /// No description provided for @wallpaperViewAnime.
  ///
  /// In zh_Hans, this message translates to:
  /// **'查看番剧'**
  String get wallpaperViewAnime;

  /// No description provided for @wallpaperPrevious.
  ///
  /// In zh_Hans, this message translates to:
  /// **'上一张'**
  String get wallpaperPrevious;

  /// No description provided for @wallpaperNext.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下一张'**
  String get wallpaperNext;

  /// No description provided for @wallpaperThumbnail.
  ///
  /// In zh_Hans, this message translates to:
  /// **'第 {index} 张图片'**
  String wallpaperThumbnail(int index);

  /// No description provided for @wallpaperActionFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'操作失败，请重试'**
  String get wallpaperActionFailed;

  /// No description provided for @wallpapers.
  ///
  /// In zh_Hans, this message translates to:
  /// **'壁纸'**
  String get wallpapers;

  /// No description provided for @changePassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'修改密码'**
  String get changePassword;

  /// No description provided for @oldPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'旧密码'**
  String get oldPassword;

  /// No description provided for @enterOldPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入旧密码'**
  String get enterOldPassword;

  /// No description provided for @changePasswordDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'修改成功后，所有设备的登录会话都会失效，请使用新密码重新登录。'**
  String get changePasswordDescription;

  /// No description provided for @passwordChangeSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'密码修改成功，请使用新密码重新登录'**
  String get passwordChangeSuccess;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'修改密码失败，请重试'**
  String get passwordChangeFailed;

  /// No description provided for @generalSettingsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'通用设置'**
  String get generalSettingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'语言'**
  String get languageLabel;

  /// No description provided for @echImageLoading.
  ///
  /// In zh_Hans, this message translates to:
  /// **'ECH 图片加载优化'**
  String get echImageLoading;

  /// No description provided for @echImageLoadingDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'通过 ECH 访问已配置域名的图片'**
  String get echImageLoadingDescription;

  /// No description provided for @echImageRoute.
  ///
  /// In zh_Hans, this message translates to:
  /// **'ECH 图片连接'**
  String get echImageRoute;

  /// No description provided for @echImageRouteHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'添加需要通过 ECH 访问的图片域名。每个域名可分别配置固定 IP，留空时使用 DNS 解析。域名需发布可用的 ECH 配置。'**
  String get echImageRouteHint;

  /// No description provided for @echImageAddHost.
  ///
  /// In zh_Hans, this message translates to:
  /// **'添加域名'**
  String get echImageAddHost;

  /// No description provided for @echImageDuplicateHost.
  ///
  /// In zh_Hans, this message translates to:
  /// **'域名不能重复'**
  String get echImageDuplicateHost;

  /// No description provided for @echImageHost.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片域名'**
  String get echImageHost;

  /// No description provided for @echImageFixedIp.
  ///
  /// In zh_Hans, this message translates to:
  /// **'固定 IP'**
  String get echImageFixedIp;

  /// No description provided for @echImageAddIp.
  ///
  /// In zh_Hans, this message translates to:
  /// **'添加 IP'**
  String get echImageAddIp;

  /// No description provided for @echImageSave.
  ///
  /// In zh_Hans, this message translates to:
  /// **'保存'**
  String get echImageSave;

  /// No description provided for @echImageRestoreDefaults.
  ///
  /// In zh_Hans, this message translates to:
  /// **'恢复默认值'**
  String get echImageRestoreDefaults;

  /// No description provided for @echImageRestartRequired.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更改将在重启应用后生效。'**
  String get echImageRestartRequired;

  /// No description provided for @echImageAutomaticIp.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自动解析 IP'**
  String get echImageAutomaticIp;

  /// No description provided for @echImageInvalidHost.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入有效域名，不含协议或路径'**
  String get echImageInvalidHost;

  /// No description provided for @echImageIpRequired.
  ///
  /// In zh_Hans, this message translates to:
  /// **'IP 不能为空'**
  String get echImageIpRequired;

  /// No description provided for @echImageInvalidIp.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入有效的 IPv4 或 IPv6 地址'**
  String get echImageInvalidIp;

  /// No description provided for @selectLanguageTooltip.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选择语言'**
  String get selectLanguageTooltip;

  /// No description provided for @simplifiedChinese.
  ///
  /// In zh_Hans, this message translates to:
  /// **'简体中文'**
  String get simplifiedChinese;

  /// No description provided for @traditionalChineseTaiwan.
  ///
  /// In zh_Hans, this message translates to:
  /// **'繁體中文（台灣）'**
  String get traditionalChineseTaiwan;

  /// No description provided for @traditionalChineseHongKong.
  ///
  /// In zh_Hans, this message translates to:
  /// **'繁體中文（香港）'**
  String get traditionalChineseHongKong;

  /// No description provided for @englishLanguage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'English'**
  String get englishLanguage;

  /// No description provided for @recommend.
  ///
  /// In zh_Hans, this message translates to:
  /// **'推荐'**
  String get recommend;

  /// No description provided for @mine.
  ///
  /// In zh_Hans, this message translates to:
  /// **'我的'**
  String get mine;

  /// No description provided for @anime.
  ///
  /// In zh_Hans, this message translates to:
  /// **'动漫'**
  String get anime;

  /// No description provided for @community.
  ///
  /// In zh_Hans, this message translates to:
  /// **'社区'**
  String get community;

  /// No description provided for @searchAnimeHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索动漫番剧...'**
  String get searchAnimeHint;

  /// No description provided for @viewMore.
  ///
  /// In zh_Hans, this message translates to:
  /// **'查看更多'**
  String get viewMore;

  /// No description provided for @watchedProgress.
  ///
  /// In zh_Hans, this message translates to:
  /// **'看到{episode}话 {progress}'**
  String watchedProgress(Object episode, Object progress);

  /// No description provided for @popularAnimeTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'热门动画'**
  String get popularAnimeTitle;

  /// No description provided for @fitAuto.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自动填充'**
  String get fitAuto;

  /// No description provided for @fitCrop.
  ///
  /// In zh_Hans, this message translates to:
  /// **'裁剪填充'**
  String get fitCrop;

  /// No description provided for @fitStretch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'拉伸填充'**
  String get fitStretch;

  /// No description provided for @buffering.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在缓冲...'**
  String get buffering;

  /// No description provided for @loadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载失败'**
  String get loadFailed;

  /// No description provided for @updateAvailable.
  ///
  /// In zh_Hans, this message translates to:
  /// **'有版本更新'**
  String get updateAvailable;

  /// No description provided for @disableAutoUpdate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'取消自动更新'**
  String get disableAutoUpdate;

  /// No description provided for @updateLater.
  ///
  /// In zh_Hans, this message translates to:
  /// **'稍后更新'**
  String get updateLater;

  /// No description provided for @cancelDownload.
  ///
  /// In zh_Hans, this message translates to:
  /// **'取消下载'**
  String get cancelDownload;

  /// No description provided for @updateNow.
  ///
  /// In zh_Hans, this message translates to:
  /// **'立即更新'**
  String get updateNow;

  /// No description provided for @updateDownloadHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'安装包会在 GitHub 仓库中下载，国内网络速度较慢，请使用代理改善网络'**
  String get updateDownloadHint;

  /// No description provided for @downloading.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在下载...'**
  String get downloading;

  /// No description provided for @selectDownloadSource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请选择下载地址:'**
  String get selectDownloadSource;

  /// No description provided for @checkForUpdates.
  ///
  /// In zh_Hans, this message translates to:
  /// **'检查更新'**
  String get checkForUpdates;

  /// No description provided for @checkingForUpdates.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在检查更新…'**
  String get checkingForUpdates;

  /// No description provided for @latestVersion.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前为最新版本'**
  String get latestVersion;

  /// No description provided for @downloadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载失败'**
  String get downloadFailed;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更新下载失败: {error}'**
  String updateDownloadFailed(Object error);

  /// No description provided for @downloadCancelled.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载已取消'**
  String get downloadCancelled;

  /// No description provided for @downloadCancelledMessage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已取消下载'**
  String get downloadCancelledMessage;

  /// No description provided for @downloadComplete.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载完成'**
  String get downloadComplete;

  /// No description provided for @packageDownloaded.
  ///
  /// In zh_Hans, this message translates to:
  /// **'安装包已下载完成'**
  String get packageDownloaded;

  /// No description provided for @openFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'打开失败'**
  String get openFailed;

  /// No description provided for @openFileManagerFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无法打开文件管理器: {error}'**
  String openFileManagerFailed(Object error);

  /// No description provided for @openPackageFolder.
  ///
  /// In zh_Hans, this message translates to:
  /// **'打开安装包文件夹'**
  String get openPackageFolder;

  /// No description provided for @openSourceLicense.
  ///
  /// In zh_Hans, this message translates to:
  /// **'开源协议'**
  String get openSourceLicense;

  /// No description provided for @noLicenseInfo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无许可证信息'**
  String get noLicenseInfo;

  /// No description provided for @reload.
  ///
  /// In zh_Hans, this message translates to:
  /// **'重新加载'**
  String get reload;

  /// No description provided for @todayBroadcast.
  ///
  /// In zh_Hans, this message translates to:
  /// **'今日放送'**
  String get todayBroadcast;

  /// No description provided for @animeScheduleTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'新番时间表'**
  String get animeScheduleTitle;

  /// No description provided for @back.
  ///
  /// In zh_Hans, this message translates to:
  /// **'返回'**
  String get back;

  /// No description provided for @monday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'周一'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'周二'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'周三'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'周四'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'周五'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'周六'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'周日'**
  String get sunday;

  /// No description provided for @releaseCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{count}部'**
  String releaseCount(Object count);

  /// No description provided for @noUpdatesOnWeekday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{weekday}无番剧更新'**
  String noUpdatesOnWeekday(Object weekday);

  /// No description provided for @animeCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'番剧数量'**
  String get animeCount;

  /// No description provided for @totalWatchers.
  ///
  /// In zh_Hans, this message translates to:
  /// **'总观看人数'**
  String get totalWatchers;

  /// No description provided for @communityOnlineTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'社区在线'**
  String get communityOnlineTitle;

  /// No description provided for @communityOnlineSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'因为热爱而相聚 · 与更多同好一起看番'**
  String get communityOnlineSubtitle;

  /// No description provided for @communityOnlineVersionNotice.
  ///
  /// In zh_Hans, this message translates to:
  /// **'社区在线仅展示 2.6.0+版本 的在线用户'**
  String get communityOnlineVersionNotice;

  /// No description provided for @communityConnectionConnected.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已连接 · 实时更新'**
  String get communityConnectionConnected;

  /// No description provided for @communityConnectionConnecting.
  ///
  /// In zh_Hans, this message translates to:
  /// **'连接中'**
  String get communityConnectionConnecting;

  /// No description provided for @communityConnectionReconnecting.
  ///
  /// In zh_Hans, this message translates to:
  /// **'重连中'**
  String get communityConnectionReconnecting;

  /// No description provided for @communityConnectionError.
  ///
  /// In zh_Hans, this message translates to:
  /// **'连接失败'**
  String get communityConnectionError;

  /// No description provided for @communityConnectionDisconnected.
  ///
  /// In zh_Hans, this message translates to:
  /// **'未连接'**
  String get communityConnectionDisconnected;

  /// No description provided for @communityConnectionRetry.
  ///
  /// In zh_Hans, this message translates to:
  /// **'重试连接'**
  String get communityConnectionRetry;

  /// No description provided for @watchingAnimeTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在观看的番剧'**
  String get watchingAnimeTitle;

  /// No description provided for @watchingAnimeSummary.
  ///
  /// In zh_Hans, this message translates to:
  /// **'共 {count} 部 · {viewers} 人正在观看'**
  String watchingAnimeSummary(Object count, Object viewers);

  /// No description provided for @communityOnlineSummary.
  ///
  /// In zh_Hans, this message translates to:
  /// **'总在线 {total} 人 · 匿名 {anonymous} · 登录 {loggedIn}'**
  String communityOnlineSummary(Object total, Object anonymous, Object loggedIn);

  /// No description provided for @totalOnlineUsers.
  ///
  /// In zh_Hans, this message translates to:
  /// **'总人数'**
  String get totalOnlineUsers;

  /// No description provided for @anonymousUsers.
  ///
  /// In zh_Hans, this message translates to:
  /// **'匿名'**
  String get anonymousUsers;

  /// No description provided for @loggedInUsers.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录'**
  String get loggedInUsers;

  /// No description provided for @watchingPeople.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{count} 人在看'**
  String watchingPeople(Object count);

  /// No description provided for @noUsersWatchingAnime.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前还没有用户在观看番剧'**
  String get noUsersWatchingAnime;

  /// No description provided for @averageRating.
  ///
  /// In zh_Hans, this message translates to:
  /// **'平均评分'**
  String get averageRating;

  /// No description provided for @calendarSummary.
  ///
  /// In zh_Hans, this message translates to:
  /// **'周{weekday}上映{releases}部,总{viewers}人收看'**
  String calendarSummary(Object weekday, Object releases, Object viewers);

  /// No description provided for @noUpdatesToday.
  ///
  /// In zh_Hans, this message translates to:
  /// **'今日无番剧更新'**
  String get noUpdatesToday;

  /// No description provided for @forumUnderConstruction.
  ///
  /// In zh_Hans, this message translates to:
  /// **'施工中...'**
  String get forumUnderConstruction;

  /// No description provided for @rankingTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'排行榜'**
  String get rankingTitle;

  /// No description provided for @allYears.
  ///
  /// In zh_Hans, this message translates to:
  /// **'全部年份'**
  String get allYears;

  /// No description provided for @allMonths.
  ///
  /// In zh_Hans, this message translates to:
  /// **'全部月份'**
  String get allMonths;

  /// No description provided for @all.
  ///
  /// In zh_Hans, this message translates to:
  /// **'全部'**
  String get all;

  /// No description provided for @yearSuffix.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{year}年'**
  String yearSuffix(Object year);

  /// No description provided for @monthSuffix.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{month}月'**
  String monthSuffix(Object month);

  /// No description provided for @sortRank.
  ///
  /// In zh_Hans, this message translates to:
  /// **'排名'**
  String get sortRank;

  /// No description provided for @sortTrends.
  ///
  /// In zh_Hans, this message translates to:
  /// **'热门'**
  String get sortTrends;

  /// No description provided for @sortDate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'日期'**
  String get sortDate;

  /// No description provided for @filter.
  ///
  /// In zh_Hans, this message translates to:
  /// **'筛选'**
  String get filter;

  /// No description provided for @resetFilters.
  ///
  /// In zh_Hans, this message translates to:
  /// **'重置'**
  String get resetFilters;

  /// No description provided for @filterWallpapers.
  ///
  /// In zh_Hans, this message translates to:
  /// **'筛选壁纸'**
  String get filterWallpapers;

  /// No description provided for @sortLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'排序方式'**
  String get sortLabel;

  /// No description provided for @wallpaperKeywordHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'输入番剧关键词'**
  String get wallpaperKeywordHint;

  /// No description provided for @rankingEnd.
  ///
  /// In zh_Hans, this message translates to:
  /// **'到底了'**
  String get rankingEnd;

  /// No description provided for @rankingLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载失败: {error}'**
  String rankingLoadFailed(Object error);

  /// No description provided for @retry.
  ///
  /// In zh_Hans, this message translates to:
  /// **'重试'**
  String get retry;

  /// No description provided for @tagsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'标签'**
  String get tagsTitle;

  /// No description provided for @detailsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'详情'**
  String get detailsTitle;

  /// No description provided for @charactersTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'角色'**
  String get charactersTitle;

  /// No description provided for @charactersLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载角色信息失败'**
  String get charactersLoadFailed;

  /// No description provided for @noCharacters.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无角色信息'**
  String get noCharacters;

  /// No description provided for @characterWorks.
  ///
  /// In zh_Hans, this message translates to:
  /// **'出演'**
  String get characterWorks;

  /// No description provided for @backToTop.
  ///
  /// In zh_Hans, this message translates to:
  /// **'返回顶部'**
  String get backToTop;

  /// No description provided for @noComments.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无吐槽'**
  String get noComments;

  /// No description provided for @characterWorksLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载出演作品失败'**
  String get characterWorksLoadFailed;

  /// No description provided for @noCharacterWorks.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无出演作品'**
  String get noCharacterWorks;

  /// No description provided for @viewDetails.
  ///
  /// In zh_Hans, this message translates to:
  /// **'查看详情'**
  String get viewDetails;

  /// No description provided for @producersTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'制作人'**
  String get producersTitle;

  /// No description provided for @relatedTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'关联条目'**
  String get relatedTitle;

  /// No description provided for @commentsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'吐槽'**
  String get commentsTitle;

  /// No description provided for @episodeCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'全{count}话'**
  String episodeCount(Object count);

  /// No description provided for @confirmAllWatched.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确认全部已看'**
  String get confirmAllWatched;

  /// No description provided for @confirmAllWatchedMessage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定将该番剧的全部剧集标记为已看吗？'**
  String get confirmAllWatchedMessage;

  /// No description provided for @markAllWatchedSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已将全部剧集标记为已看'**
  String get markAllWatchedSuccess;

  /// No description provided for @loadedEpisodes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已加载 {count} 集'**
  String loadedEpisodes(Object count);

  /// No description provided for @allWatched.
  ///
  /// In zh_Hans, this message translates to:
  /// **'全部已看'**
  String get allWatched;

  /// No description provided for @yourRating.
  ///
  /// In zh_Hans, this message translates to:
  /// **'你的评分:{rating}'**
  String yourRating(Object rating);

  /// No description provided for @ratingCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'({count})人评分'**
  String ratingCount(Object count);

  /// No description provided for @collectionCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{count}收藏/'**
  String collectionCount(Object count);

  /// No description provided for @watchingCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{count}在看/'**
  String watchingCount(Object count);

  /// No description provided for @droppedCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{count}抛弃'**
  String droppedCount(Object count);

  /// No description provided for @pleaseLogin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请先登录'**
  String get pleaseLogin;

  /// No description provided for @loginBeforeDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请先登录后再发送弹幕'**
  String get loginBeforeDanmaku;

  /// No description provided for @tip.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提示'**
  String get tip;

  /// No description provided for @danmakuSent.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕发送成功'**
  String get danmakuSent;

  /// No description provided for @danmakuUnsupported.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前状态不支持发送弹幕'**
  String get danmakuUnsupported;

  /// No description provided for @episodeSelection.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选集'**
  String get episodeSelection;

  /// No description provided for @subjectStillsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'预览图'**
  String get subjectStillsTitle;

  /// No description provided for @switchToList.
  ///
  /// In zh_Hans, this message translates to:
  /// **'切换到列表'**
  String get switchToList;

  /// No description provided for @switchToGrid.
  ///
  /// In zh_Hans, this message translates to:
  /// **'切换到网格'**
  String get switchToGrid;

  /// No description provided for @fetchingEpisodes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在获取剧集...'**
  String get fetchingEpisodes;

  /// No description provided for @episodeLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集获取失败'**
  String get episodeLoadFailed;

  /// No description provided for @noEpisodeData.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无章节数据'**
  String get noEpisodeData;

  /// No description provided for @updatedProgress.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已更新观看进度'**
  String get updatedProgress;

  /// No description provided for @updateFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更新失败'**
  String get updateFailed;

  /// No description provided for @commentCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'评论数 {count}'**
  String commentCount(Object count);

  /// No description provided for @commentLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'评论加载失败'**
  String get commentLoadFailed;

  /// No description provided for @defaultSort.
  ///
  /// In zh_Hans, this message translates to:
  /// **'默认'**
  String get defaultSort;

  /// No description provided for @commentsAction.
  ///
  /// In zh_Hans, this message translates to:
  /// **'评论'**
  String get commentsAction;

  /// No description provided for @danmakuSource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕源:'**
  String get danmakuSource;

  /// No description provided for @totalDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'总装填({count})条弹幕'**
  String totalDanmaku(Object count);

  /// No description provided for @switchDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'切换弹幕'**
  String get switchDanmaku;

  /// No description provided for @enterTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入标题'**
  String get enterTitle;

  /// No description provided for @searchResults.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索结果:'**
  String get searchResults;

  /// No description provided for @cancel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @submit.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提交'**
  String get submit;

  /// No description provided for @noDanmakuEpisodes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无剧集数据'**
  String get noDanmakuEpisodes;

  /// No description provided for @close.
  ///
  /// In zh_Hans, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @videoSource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'数据源'**
  String get videoSource;

  /// No description provided for @autoSelectingResource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自动选择资源中'**
  String get autoSelectingResource;

  /// No description provided for @switchSource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'切换源'**
  String get switchSource;

  /// No description provided for @chooseLocalVideo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选择本地视频'**
  String get chooseLocalVideo;

  /// No description provided for @preparingLocalVideo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在准备本地视频'**
  String get preparingLocalVideo;

  /// No description provided for @localVideoSource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'本地视频'**
  String get localVideoSource;

  /// No description provided for @videoSourceResolving.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在解析视频源…'**
  String get videoSourceResolving;

  /// No description provided for @videoSourceReady.
  ///
  /// In zh_Hans, this message translates to:
  /// **'资源解析成功，准备播放…'**
  String get videoSourceReady;

  /// No description provided for @openingLocalVideo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在打开本地视频…'**
  String get openingLocalVideo;

  /// No description provided for @videoSourceResolutionTimedOut.
  ///
  /// In zh_Hans, this message translates to:
  /// **'视频解析超时，请重试。'**
  String get videoSourceResolutionTimedOut;

  /// No description provided for @videoSourceResolutionFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'视频解析失败，请切换视频源重试。'**
  String get videoSourceResolutionFailed;

  /// No description provided for @localVideoNoTrack.
  ///
  /// In zh_Hans, this message translates to:
  /// **'所选文件没有可播放的视频轨道，请选择视频文件。'**
  String get localVideoNoTrack;

  /// No description provided for @localVideoValidationTimedOut.
  ///
  /// In zh_Hans, this message translates to:
  /// **'视频校验超时。文件可能已损坏，或当前内核不支持该格式或编码。请重试或切换内核。'**
  String get localVideoValidationTimedOut;

  /// No description provided for @localVideoOpenFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无法打开本地视频。文件可能无法读取、已损坏或不受当前内核支持。请选择其他文件或切换内核。'**
  String get localVideoOpenFailed;

  /// No description provided for @localVideoPlaybackFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'本地视频播放失败，请选择其他文件或切换内核。'**
  String get localVideoPlaybackFailed;

  /// No description provided for @onlineVideoPlaybackFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'视频播放失败，请切换视频源重试。'**
  String get onlineVideoPlaybackFailed;

  /// No description provided for @sourceActions.
  ///
  /// In zh_Hans, this message translates to:
  /// **'数据源操作'**
  String get sourceActions;

  /// No description provided for @openPlaybackPage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'浏览器播放页面'**
  String get openPlaybackPage;

  /// No description provided for @copySourceLink.
  ///
  /// In zh_Hans, this message translates to:
  /// **'复制数据源链接'**
  String get copySourceLink;

  /// No description provided for @copied.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已复制'**
  String get copied;

  /// No description provided for @sourceLinkCopied.
  ///
  /// In zh_Hans, this message translates to:
  /// **'数据源链接已复制'**
  String get sourceLinkCopied;

  /// No description provided for @lineLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'线路: {line}'**
  String lineLabel(Object line);

  /// No description provided for @recommendationsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'相关推荐'**
  String get recommendationsTitle;

  /// No description provided for @recommendationAd.
  ///
  /// In zh_Hans, this message translates to:
  /// **'广告'**
  String get recommendationAd;

  /// No description provided for @recommendationLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'推荐数据获取失败'**
  String get recommendationLoadFailed;

  /// No description provided for @videoSettingsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'视频设置'**
  String get videoSettingsTitle;

  /// No description provided for @playbackInfoTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放信息'**
  String get playbackInfoTitle;

  /// No description provided for @playbackInfoStatus.
  ///
  /// In zh_Hans, this message translates to:
  /// **'状态'**
  String get playbackInfoStatus;

  /// No description provided for @playbackInfoMediaTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'标题'**
  String get playbackInfoMediaTitle;

  /// No description provided for @playbackInfoEpisode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'集数'**
  String get playbackInfoEpisode;

  /// No description provided for @playbackInfoVideoUrl.
  ///
  /// In zh_Hans, this message translates to:
  /// **'视频 URL'**
  String get playbackInfoVideoUrl;

  /// No description provided for @playbackInfoUserAgent.
  ///
  /// In zh_Hans, this message translates to:
  /// **'User-Agent'**
  String get playbackInfoUserAgent;

  /// No description provided for @playbackInfoProgress.
  ///
  /// In zh_Hans, this message translates to:
  /// **'进度'**
  String get playbackInfoProgress;

  /// No description provided for @playbackInfoResolution.
  ///
  /// In zh_Hans, this message translates to:
  /// **'分辨率'**
  String get playbackInfoResolution;

  /// No description provided for @playbackInfoFrameRate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'帧率'**
  String get playbackInfoFrameRate;

  /// No description provided for @playbackInfoVideoCodec.
  ///
  /// In zh_Hans, this message translates to:
  /// **'视频编码'**
  String get playbackInfoVideoCodec;

  /// No description provided for @playbackInfoVideoBitrate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'视频码率'**
  String get playbackInfoVideoBitrate;

  /// No description provided for @playbackInfoAudioCodec.
  ///
  /// In zh_Hans, this message translates to:
  /// **'音频编码'**
  String get playbackInfoAudioCodec;

  /// No description provided for @playbackInfoAudioBitrate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'音频码率'**
  String get playbackInfoAudioBitrate;

  /// No description provided for @playbackInfoAudioFormat.
  ///
  /// In zh_Hans, this message translates to:
  /// **'音频格式'**
  String get playbackInfoAudioFormat;

  /// No description provided for @playbackInfoInputRate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'实时输入'**
  String get playbackInfoInputRate;

  /// No description provided for @playbackInfoIdle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'空闲'**
  String get playbackInfoIdle;

  /// No description provided for @playbackInfoPlaying.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放中'**
  String get playbackInfoPlaying;

  /// No description provided for @paused.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已暂停'**
  String get paused;

  /// No description provided for @playbackInfoCompleted.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已播完'**
  String get playbackInfoCompleted;

  /// No description provided for @playbackInfoSwitchingKernel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在切换内核'**
  String get playbackInfoSwitchingKernel;

  /// No description provided for @playbackInfoSoftwareDecoding.
  ///
  /// In zh_Hans, this message translates to:
  /// **'软件解码'**
  String get playbackInfoSoftwareDecoding;

  /// No description provided for @scheduledOff.
  ///
  /// In zh_Hans, this message translates to:
  /// **'定时关闭'**
  String get scheduledOff;

  /// No description provided for @minutesUnit.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{count}分钟'**
  String minutesUnit(Object count);

  /// No description provided for @hoursUnit.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{count}小时'**
  String hoursUnit(Object count);

  /// No description provided for @hoursMinutesUnit.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{hours}小时{minutes}分钟'**
  String hoursMinutesUnit(Object hours, Object minutes);

  /// No description provided for @confirm.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定'**
  String get confirm;

  /// No description provided for @moreSettingsBuilding.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更多设置正在施工中...'**
  String get moreSettingsBuilding;

  /// No description provided for @lockPlayerControls.
  ///
  /// In zh_Hans, this message translates to:
  /// **'锁定播放控件'**
  String get lockPlayerControls;

  /// No description provided for @unlockPlayerControls.
  ///
  /// In zh_Hans, this message translates to:
  /// **'解锁播放控件'**
  String get unlockPlayerControls;

  /// No description provided for @exitFullscreen.
  ///
  /// In zh_Hans, this message translates to:
  /// **'退出全屏'**
  String get exitFullscreen;

  /// No description provided for @skipSeconds.
  ///
  /// In zh_Hans, this message translates to:
  /// **'跳过{seconds}秒'**
  String skipSeconds(Object seconds);

  /// No description provided for @settings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'设置'**
  String get settings;

  /// No description provided for @turnOffDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'关闭弹幕'**
  String get turnOffDanmaku;

  /// No description provided for @turnOnDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'开启弹幕'**
  String get turnOnDanmaku;

  /// No description provided for @danmakuSettings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕设置'**
  String get danmakuSettings;

  /// No description provided for @loginToSendDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录后才能发送弹幕'**
  String get loginToSendDanmaku;

  /// No description provided for @pause.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂停'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放'**
  String get play;

  /// No description provided for @nextEpisode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下一集'**
  String get nextEpisode;

  /// No description provided for @playbackRate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'倍速'**
  String get playbackRate;

  /// No description provided for @sendDanmakuHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'发送弹幕...'**
  String get sendDanmakuHint;

  /// No description provided for @waitToSendDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请等待{seconds}秒后再发…'**
  String waitToSendDanmaku(Object seconds);

  /// No description provided for @collectionPlanToWatch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'想看'**
  String get collectionPlanToWatch;

  /// No description provided for @collectionWatched.
  ///
  /// In zh_Hans, this message translates to:
  /// **'看过'**
  String get collectionWatched;

  /// No description provided for @collectionWatching.
  ///
  /// In zh_Hans, this message translates to:
  /// **'在看'**
  String get collectionWatching;

  /// No description provided for @collectionOnHold.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搁置'**
  String get collectionOnHold;

  /// No description provided for @collectionAbandoned.
  ///
  /// In zh_Hans, this message translates to:
  /// **'抛弃'**
  String get collectionAbandoned;

  /// No description provided for @cancelCollection.
  ///
  /// In zh_Hans, this message translates to:
  /// **'取消收藏'**
  String get cancelCollection;

  /// No description provided for @searchCollection.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索收藏'**
  String get searchCollection;

  /// No description provided for @filterCollection.
  ///
  /// In zh_Hans, this message translates to:
  /// **'筛选收藏'**
  String get filterCollection;

  /// No description provided for @collectionSortWatch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'最近'**
  String get collectionSortWatch;

  /// No description provided for @collectionKeywordHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'输入收藏关键词'**
  String get collectionKeywordHint;

  /// No description provided for @search.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索'**
  String get search;

  /// No description provided for @imageSearch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片搜索'**
  String get imageSearch;

  /// No description provided for @switchToUploadImage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'改为上传图片文件'**
  String get switchToUploadImage;

  /// No description provided for @switchToImageUrl.
  ///
  /// In zh_Hans, this message translates to:
  /// **'改为输入图片 URL'**
  String get switchToImageUrl;

  /// No description provided for @searching.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索中...'**
  String get searching;

  /// No description provided for @startSearch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'开始搜索'**
  String get startSearch;

  /// No description provided for @tapToSelectImage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'点击选择图片'**
  String get tapToSelectImage;

  /// No description provided for @supportedImageFormats.
  ///
  /// In zh_Hans, this message translates to:
  /// **'支持 JPG、PNG、WEBP 格式'**
  String get supportedImageFormats;

  /// No description provided for @imagePreviewFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片预览失败'**
  String get imagePreviewFailed;

  /// No description provided for @imageSelected.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已选择图片'**
  String get imageSelected;

  /// No description provided for @tapToReselectImage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'点击可重新选择图片'**
  String get tapToReselectImage;

  /// No description provided for @reselect.
  ///
  /// In zh_Hans, this message translates to:
  /// **'重新选择'**
  String get reselect;

  /// No description provided for @enterImageUrl.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入图片链接'**
  String get enterImageUrl;

  /// No description provided for @clear.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清除'**
  String get clear;

  /// No description provided for @enterImageUrlToPreview.
  ///
  /// In zh_Hans, this message translates to:
  /// **'输入图片链接后预览'**
  String get enterImageUrlToPreview;

  /// No description provided for @imageLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片加载失败'**
  String get imageLoadFailed;

  /// No description provided for @checkImageUrl.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请检查链接是否有效'**
  String get checkImageUrl;

  /// No description provided for @recognizingImage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在识别图片'**
  String get recognizingImage;

  /// No description provided for @matchingAnimeFromImage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请稍候，正在从截图中匹配番剧信息'**
  String get matchingAnimeFromImage;

  /// No description provided for @imageSearchResultPlaceholder.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索结果将在这里展示'**
  String get imageSearchResultPlaceholder;

  /// No description provided for @noImageSearchResults.
  ///
  /// In zh_Hans, this message translates to:
  /// **'未获取到搜索结果'**
  String get noImageSearchResults;

  /// No description provided for @startImageSearchHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选择图片文件或输入图片链接后开始搜索'**
  String get startImageSearchHint;

  /// No description provided for @recognitionResults.
  ///
  /// In zh_Hans, this message translates to:
  /// **'识别结果'**
  String get recognitionResults;

  /// No description provided for @originalAspectRatioTip.
  ///
  /// In zh_Hans, this message translates to:
  /// **'仅支持使用原始比例番剧截图搜索结果'**
  String get originalAspectRatioTip;

  /// No description provided for @clearScreenshotTip.
  ///
  /// In zh_Hans, this message translates to:
  /// **'截图应清晰，避免过度压缩或添加水印'**
  String get clearScreenshotTip;

  /// No description provided for @searchEnginePoweredBy.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索引擎由 '**
  String get searchEnginePoweredBy;

  /// No description provided for @providesSupport.
  ///
  /// In zh_Hans, this message translates to:
  /// **' 提供支持'**
  String get providesSupport;

  /// No description provided for @searchAnimeByImage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'以图搜番'**
  String get searchAnimeByImage;

  /// No description provided for @searchSuggestions.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索建议'**
  String get searchSuggestions;

  /// No description provided for @searchResultCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索到 {count} 条内容'**
  String searchResultCount(Object count);

  /// No description provided for @enterKeywordToSearch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'输入关键词开始搜索'**
  String get enterKeywordToSearch;

  /// No description provided for @searchHistory.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索历史'**
  String get searchHistory;

  /// No description provided for @clearAll.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清除全部'**
  String get clearAll;

  /// No description provided for @delete.
  ///
  /// In zh_Hans, this message translates to:
  /// **'删除'**
  String get delete;

  /// No description provided for @refreshFailedRetry.
  ///
  /// In zh_Hans, this message translates to:
  /// **'刷新失败，请稍后重试'**
  String get refreshFailedRetry;

  /// No description provided for @noData.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无数据'**
  String get noData;

  /// No description provided for @noMore.
  ///
  /// In zh_Hans, this message translates to:
  /// **'没有更多了'**
  String get noMore;

  /// No description provided for @loginToCollect.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录后收藏'**
  String get loginToCollect;

  /// No description provided for @collectionLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载失败，请稍后重试'**
  String get collectionLoadFailed;

  /// No description provided for @collectionLoadMoreFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载更多失败，请稍后重试'**
  String get collectionLoadMoreFailed;

  /// No description provided for @moreMenu.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更多菜单'**
  String get moreMenu;

  /// No description provided for @profileLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'获取用户资料失败'**
  String get profileLoadFailed;

  /// No description provided for @profileExpired.
  ///
  /// In zh_Hans, this message translates to:
  /// **'用户资料已失效'**
  String get profileExpired;

  /// No description provided for @noUserProfile.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无用户资料'**
  String get noUserProfile;

  /// No description provided for @confirmLogout.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确认退出'**
  String get confirmLogout;

  /// No description provided for @logoutConfirmation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定要退出登录吗？'**
  String get logoutConfirmation;

  /// No description provided for @logout.
  ///
  /// In zh_Hans, this message translates to:
  /// **'退出登录'**
  String get logout;

  /// No description provided for @playbackHistory.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放记录'**
  String get playbackHistory;

  /// No description provided for @clearSearch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清除搜索'**
  String get clearSearch;

  /// No description provided for @refreshCurrentTab.
  ///
  /// In zh_Hans, this message translates to:
  /// **'刷新当前标签'**
  String get refreshCurrentTab;

  /// No description provided for @showUserInfo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'显示用户信息'**
  String get showUserInfo;

  /// No description provided for @hideUserInfo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'隐藏用户信息'**
  String get hideUserInfo;

  /// No description provided for @joinedDate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{date}加入'**
  String joinedDate(Object date);

  /// No description provided for @userInfoSettings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'用户信息'**
  String get userInfoSettings;

  /// No description provided for @accountSettings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'账户设置'**
  String get accountSettings;

  /// No description provided for @appAppearance.
  ///
  /// In zh_Hans, this message translates to:
  /// **'应用与外观'**
  String get appAppearance;

  /// No description provided for @themeStyle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'主题样式'**
  String get themeStyle;

  /// No description provided for @playbackResources.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放资源'**
  String get playbackResources;

  /// No description provided for @sourceManagement.
  ///
  /// In zh_Hans, this message translates to:
  /// **'数据源管理'**
  String get sourceManagement;

  /// No description provided for @playerSettings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放器设置'**
  String get playerSettings;

  /// No description provided for @playerShortcuts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放器快捷键'**
  String get playerShortcuts;

  /// No description provided for @playerShortcutsDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'在播放页面使用以下键盘快捷键控制播放器。'**
  String get playerShortcutsDescription;

  /// No description provided for @playerShortcutPlayPause.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放 / 暂停'**
  String get playerShortcutPlayPause;

  /// No description provided for @playerShortcutSeekBackward.
  ///
  /// In zh_Hans, this message translates to:
  /// **'快退'**
  String get playerShortcutSeekBackward;

  /// No description provided for @playerShortcutSeekForward.
  ///
  /// In zh_Hans, this message translates to:
  /// **'快进'**
  String get playerShortcutSeekForward;

  /// No description provided for @playerShortcutSeekSeconds.
  ///
  /// In zh_Hans, this message translates to:
  /// **'每次 {seconds} 秒'**
  String playerShortcutSeekSeconds(int seconds);

  /// No description provided for @playerShortcutSpeedUp.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提高播放倍速'**
  String get playerShortcutSpeedUp;

  /// No description provided for @playerShortcutSpeedDown.
  ///
  /// In zh_Hans, this message translates to:
  /// **'降低播放倍速'**
  String get playerShortcutSpeedDown;

  /// No description provided for @playerShortcutResetSpeed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'恢复 1× 播放'**
  String get playerShortcutResetSpeed;

  /// No description provided for @playerShortcutSpeedStep.
  ///
  /// In zh_Hans, this message translates to:
  /// **'倍速调整幅度'**
  String get playerShortcutSpeedStep;

  /// No description provided for @playerShortcutSpeedStepValue.
  ///
  /// In zh_Hans, this message translates to:
  /// **'每次 {step}×'**
  String playerShortcutSpeedStepValue(String step);

  /// No description provided for @playerShortcutSeekSecondsRange.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入 {min}～{max} 秒的整数'**
  String playerShortcutSeekSecondsRange(int min, int max);

  /// No description provided for @playerShortcutVolumeUp.
  ///
  /// In zh_Hans, this message translates to:
  /// **'增加音量'**
  String get playerShortcutVolumeUp;

  /// No description provided for @playerShortcutVolumeDown.
  ///
  /// In zh_Hans, this message translates to:
  /// **'减少音量'**
  String get playerShortcutVolumeDown;

  /// No description provided for @playerShortcutPressKey.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请按下按键'**
  String get playerShortcutPressKey;

  /// No description provided for @playerShortcutConflict.
  ///
  /// In zh_Hans, this message translates to:
  /// **'该按键已被其他功能使用'**
  String get playerShortcutConflict;

  /// No description provided for @playerShortcutEnterFullscreen.
  ///
  /// In zh_Hans, this message translates to:
  /// **'进入全屏'**
  String get playerShortcutEnterFullscreen;

  /// No description provided for @playerShortcutScreenshot.
  ///
  /// In zh_Hans, this message translates to:
  /// **'截图'**
  String get playerShortcutScreenshot;

  /// No description provided for @playerShortcutToggleDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'开关弹幕'**
  String get playerShortcutToggleDanmaku;

  /// No description provided for @playerShortcutLongPressFastForward.
  ///
  /// In zh_Hans, this message translates to:
  /// **'长按加速'**
  String get playerShortcutLongPressFastForward;

  /// No description provided for @playbackSettings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放设置'**
  String get playbackSettings;

  /// No description provided for @otherSettings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'其他'**
  String get otherSettings;

  /// No description provided for @about.
  ///
  /// In zh_Hans, this message translates to:
  /// **'关于'**
  String get about;

  /// No description provided for @projectUpdates.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更新信息'**
  String get projectUpdates;

  /// No description provided for @projectWebsite.
  ///
  /// In zh_Hans, this message translates to:
  /// **'项目官网'**
  String get projectWebsite;

  /// No description provided for @websiteWindowOpened.
  ///
  /// In zh_Hans, this message translates to:
  /// **'官网已在独立窗口中打开'**
  String get websiteWindowOpened;

  /// No description provided for @openWebsiteWindow.
  ///
  /// In zh_Hans, this message translates to:
  /// **'打开官网窗口'**
  String get openWebsiteWindow;

  /// No description provided for @projectUpdatesLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更新信息加载失败'**
  String get projectUpdatesLoadFailed;

  /// No description provided for @errorLogs.
  ///
  /// In zh_Hans, this message translates to:
  /// **'错误日志'**
  String get errorLogs;

  /// No description provided for @errorLogsEmpty.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无日志'**
  String get errorLogsEmpty;

  /// No description provided for @errorLogsLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载日志失败'**
  String get errorLogsLoadFailed;

  /// No description provided for @errorLogsClear.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清空日志'**
  String get errorLogsClear;

  /// No description provided for @errorLogsClearConfirmation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定要清空日志吗？'**
  String get errorLogsClearConfirmation;

  /// No description provided for @errorLogsCopy.
  ///
  /// In zh_Hans, this message translates to:
  /// **'复制日志'**
  String get errorLogsCopy;

  /// No description provided for @errorLogsCopied.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已复制到剪贴板'**
  String get errorLogsCopied;

  /// No description provided for @errorLogsCleared.
  ///
  /// In zh_Hans, this message translates to:
  /// **'日志已清空'**
  String get errorLogsCleared;

  /// No description provided for @errorLogsClearFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清空日志失败'**
  String get errorLogsClearFailed;

  /// No description provided for @errorLogsCopyFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'复制日志失败'**
  String get errorLogsCopyFailed;

  /// No description provided for @errorLogsAnalyze.
  ///
  /// In zh_Hans, this message translates to:
  /// **'分析日志文件'**
  String get errorLogsAnalyze;

  /// No description provided for @errorLogsOpen.
  ///
  /// In zh_Hans, this message translates to:
  /// **'打开日志文件'**
  String get errorLogsOpen;

  /// No description provided for @errorLogsOpenFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'打开日志文件失败'**
  String get errorLogsOpenFailed;

  /// No description provided for @errorLogsShareFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'分享日志文件失败'**
  String get errorLogsShareFailed;

  /// No description provided for @themeMode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'主题模式'**
  String get themeMode;

  /// No description provided for @darkMode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'深色模式'**
  String get darkMode;

  /// No description provided for @darkModeSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'深色护眼'**
  String get darkModeSubtitle;

  /// No description provided for @lightMode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'浅色模式'**
  String get lightMode;

  /// No description provided for @lightModeSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'明亮清爽'**
  String get lightModeSubtitle;

  /// No description provided for @followSystem.
  ///
  /// In zh_Hans, this message translates to:
  /// **'跟随系统'**
  String get followSystem;

  /// No description provided for @autoAdapt.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自动适配'**
  String get autoAdapt;

  /// No description provided for @themeColor.
  ///
  /// In zh_Hans, this message translates to:
  /// **'主题颜色'**
  String get themeColor;

  /// No description provided for @fontStyle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字体样式'**
  String get fontStyle;

  /// No description provided for @customAppFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自定义应用字体'**
  String get customAppFont;

  /// No description provided for @customDanmakuFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自定义弹幕字体'**
  String get customDanmakuFont;

  /// No description provided for @followAppFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'跟随应用字体'**
  String get followAppFont;

  /// No description provided for @autoNextEpisode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自动跳转下一集'**
  String get autoNextEpisode;

  /// No description provided for @autoNextEpisodeSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放完成后自动切换到下一集'**
  String get autoNextEpisodeSubtitle;

  /// No description provided for @adBlocker.
  ///
  /// In zh_Hans, this message translates to:
  /// **'过滤广告'**
  String get adBlocker;

  /// No description provided for @adBlockerSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'过滤视频中插入的广告切片'**
  String get adBlockerSubtitle;

  /// No description provided for @skipDuration.
  ///
  /// In zh_Hans, this message translates to:
  /// **'跳过时长（秒）'**
  String get skipDuration;

  /// No description provided for @skipDurationSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'用于跳过视频 OP/ED'**
  String get skipDurationSubtitle;

  /// No description provided for @seconds.
  ///
  /// In zh_Hans, this message translates to:
  /// **'秒'**
  String get seconds;

  /// No description provided for @playbackProgress.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放进度'**
  String get playbackProgress;

  /// No description provided for @saveEpisodeProgress.
  ///
  /// In zh_Hans, this message translates to:
  /// **'保存剧集进度'**
  String get saveEpisodeProgress;

  /// No description provided for @saveEpisodeProgressSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放至90%自动保存剧集进度，下次从未观看的剧集开始播放'**
  String get saveEpisodeProgressSubtitle;

  /// No description provided for @showMiniProgressBar.
  ///
  /// In zh_Hans, this message translates to:
  /// **'显示迷你进度条'**
  String get showMiniProgressBar;

  /// No description provided for @showMiniProgressBarSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放器控件隐藏时，在底部显示迷你播放进度'**
  String get showMiniProgressBarSubtitle;

  /// No description provided for @playbackControl.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放控制'**
  String get playbackControl;

  /// No description provided for @longPressFastForwardSpeed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'长按快进速度'**
  String get longPressFastForwardSpeed;

  /// No description provided for @danmakuDisplayType.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕显示类型'**
  String get danmakuDisplayType;

  /// No description provided for @danmakuChineseConversion.
  ///
  /// In zh_Hans, this message translates to:
  /// **'简繁转换'**
  String get danmakuChineseConversion;

  /// No description provided for @danmakuFaceAnalysis.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕避让'**
  String get danmakuFaceAnalysis;

  /// No description provided for @danmakuFaceModelDownload.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载模型'**
  String get danmakuFaceModelDownload;

  /// No description provided for @inUse.
  ///
  /// In zh_Hans, this message translates to:
  /// **'使用中'**
  String get inUse;

  /// No description provided for @danmakuFaceModelSelect.
  ///
  /// In zh_Hans, this message translates to:
  /// **'使用此模型'**
  String get danmakuFaceModelSelect;

  /// No description provided for @danmakuModelApiUnknown.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无法确认模型的 API 版本'**
  String get danmakuModelApiUnknown;

  /// No description provided for @danmakuModelApiUnsupported.
  ///
  /// In zh_Hans, this message translates to:
  /// **'此模型版本需要更新应用'**
  String get danmakuModelApiUnsupported;

  /// No description provided for @danmakuFaceModelDeleteConfirmation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'删除这个已下载的模型？'**
  String get danmakuFaceModelDeleteConfirmation;

  /// No description provided for @off.
  ///
  /// In zh_Hans, this message translates to:
  /// **'关闭'**
  String get off;

  /// No description provided for @danmakuChineseToTraditional.
  ///
  /// In zh_Hans, this message translates to:
  /// **'简体转繁体'**
  String get danmakuChineseToTraditional;

  /// No description provided for @danmakuChineseToSimplified.
  ///
  /// In zh_Hans, this message translates to:
  /// **'繁体转简体'**
  String get danmakuChineseToSimplified;

  /// No description provided for @scrollingDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'滚动弹幕'**
  String get scrollingDanmaku;

  /// No description provided for @topDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'顶部弹幕'**
  String get topDanmaku;

  /// No description provided for @bottomDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'底部弹幕'**
  String get bottomDanmaku;

  /// No description provided for @danmakuSourcePlatform.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕来源平台'**
  String get danmakuSourcePlatform;

  /// No description provided for @danmakuStyle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕样式'**
  String get danmakuStyle;

  /// No description provided for @danmakuColor.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕颜色'**
  String get danmakuColor;

  /// No description provided for @showBorder.
  ///
  /// In zh_Hans, this message translates to:
  /// **'显示边框'**
  String get showBorder;

  /// No description provided for @fontStroke.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字体描边'**
  String get fontStroke;

  /// No description provided for @showColor.
  ///
  /// In zh_Hans, this message translates to:
  /// **'显示颜色'**
  String get showColor;

  /// No description provided for @massiveMode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'密集模式'**
  String get massiveMode;

  /// No description provided for @danmakuSpeedTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕速度'**
  String get danmakuSpeedTitle;

  /// No description provided for @danmakuSpeed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'速度：{percent}%'**
  String danmakuSpeed(Object percent);

  /// No description provided for @opacity.
  ///
  /// In zh_Hans, this message translates to:
  /// **'透明度'**
  String get opacity;

  /// No description provided for @fontSize.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字体大小'**
  String get fontSize;

  /// No description provided for @fontWeight.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字体粗细'**
  String get fontWeight;

  /// No description provided for @displayArea.
  ///
  /// In zh_Hans, this message translates to:
  /// **'显示区域'**
  String get displayArea;

  /// No description provided for @logoutSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已退出登录'**
  String get logoutSuccess;

  /// No description provided for @openAuthorizationFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'打开授权页面失败'**
  String get openAuthorizationFailed;

  /// No description provided for @loginStateLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载登录状态失败'**
  String get loginStateLoadFailed;

  /// No description provided for @notLoggedIn.
  ///
  /// In zh_Hans, this message translates to:
  /// **'尚未登录'**
  String get notLoggedIn;

  /// No description provided for @loginToManageAccount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录后可管理账户信息、绑定 Bangumi 账号'**
  String get loginToManageAccount;

  /// No description provided for @login.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录'**
  String get login;

  /// No description provided for @error.
  ///
  /// In zh_Hans, this message translates to:
  /// **'错误'**
  String get error;

  /// No description provided for @moreActions.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更多操作'**
  String get moreActions;

  /// No description provided for @unableOpenLink.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无法打开链接'**
  String get unableOpenLink;

  /// No description provided for @websiteLinkCopied.
  ///
  /// In zh_Hans, this message translates to:
  /// **'网站链接已复制到剪贴板'**
  String get websiteLinkCopied;

  /// No description provided for @saveImageFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'保存图片失败: {error}'**
  String saveImageFailed(Object error);

  /// No description provided for @openInBrowser.
  ///
  /// In zh_Hans, this message translates to:
  /// **'浏览器查看'**
  String get openInBrowser;

  /// No description provided for @downloadCover.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载封面'**
  String get downloadCover;

  /// No description provided for @copyWebsite.
  ///
  /// In zh_Hans, this message translates to:
  /// **'复制网站'**
  String get copyWebsite;

  /// No description provided for @loginSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录成功'**
  String get loginSuccess;

  /// No description provided for @welcomeTo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'欢迎来到 '**
  String get welcomeTo;

  /// No description provided for @loginToManageCollection.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录后进行收藏管理'**
  String get loginToManageCollection;

  /// No description provided for @email.
  ///
  /// In zh_Hans, this message translates to:
  /// **'邮箱'**
  String get email;

  /// No description provided for @password.
  ///
  /// In zh_Hans, this message translates to:
  /// **'密码'**
  String get password;

  /// No description provided for @enterEmail.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入邮箱'**
  String get enterEmail;

  /// No description provided for @invalidEmail.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入有效邮箱'**
  String get invalidEmail;

  /// No description provided for @enterPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入密码'**
  String get enterPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In zh_Hans, this message translates to:
  /// **'密码至少需要 6 位'**
  String get passwordMinLength;

  /// No description provided for @showPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'显示密码'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'隐藏密码'**
  String get hidePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'忘记密码'**
  String get forgotPassword;

  /// No description provided for @loggingIn.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录中...'**
  String get loggingIn;

  /// No description provided for @bangumiAuthorizeLogin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'Bangumi 授权登录'**
  String get bangumiAuthorizeLogin;

  /// No description provided for @bangumi.
  ///
  /// In zh_Hans, this message translates to:
  /// **'Bangumi'**
  String get bangumi;

  /// No description provided for @noAccount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'还没有账号？'**
  String get noAccount;

  /// No description provided for @registerNow.
  ///
  /// In zh_Hans, this message translates to:
  /// **'立即注册'**
  String get registerNow;

  /// No description provided for @authorizeLogin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'授权登录'**
  String get authorizeLogin;

  /// No description provided for @registerAccount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'注册账号'**
  String get registerAccount;

  /// No description provided for @registerSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'注册成功'**
  String get registerSuccess;

  /// No description provided for @registerTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'注册'**
  String get registerTitle;

  /// No description provided for @createAccount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'创建账号'**
  String get createAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加入 AnimeFlow，同步你的追番体验'**
  String get registerSubtitle;

  /// No description provided for @enterGraphicCaptcha.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请先填写图形验证码'**
  String get enterGraphicCaptcha;

  /// No description provided for @emailCodeSent.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证码已发送，请查收邮件'**
  String get emailCodeSent;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In zh_Hans, this message translates to:
  /// **'邮箱格式不正确'**
  String get invalidEmailFormat;

  /// No description provided for @confirmPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确认密码'**
  String get confirmPassword;

  /// No description provided for @passwordLengthRange.
  ///
  /// In zh_Hans, this message translates to:
  /// **'密码长度需在 6-30 位之间'**
  String get passwordLengthRange;

  /// No description provided for @enterConfirmPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请再次输入密码'**
  String get enterConfirmPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'两次输入的密码不一致'**
  String get passwordMismatch;

  /// No description provided for @emailVerificationCode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'邮箱验证码'**
  String get emailVerificationCode;

  /// No description provided for @enterEmailCode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入邮箱验证码'**
  String get enterEmailCode;

  /// No description provided for @emailCodeLength.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证码为 6 位数字'**
  String get emailCodeLength;

  /// No description provided for @haveAccountBackToLogin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已有账号？返回登录'**
  String get haveAccountBackToLogin;

  /// No description provided for @accountInfo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'账户信息'**
  String get accountInfo;

  /// No description provided for @thirdPartyAccounts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'第三方账号'**
  String get thirdPartyAccounts;

  /// No description provided for @accountActions.
  ///
  /// In zh_Hans, this message translates to:
  /// **'账户操作'**
  String get accountActions;

  /// No description provided for @nicknameUpdated.
  ///
  /// In zh_Hans, this message translates to:
  /// **'昵称已更新'**
  String get nicknameUpdated;

  /// No description provided for @waitingBangumiAuthorization.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在等待 Bangumi 授权结果...'**
  String get waitingBangumiAuthorization;

  /// No description provided for @authorizing.
  ///
  /// In zh_Hans, this message translates to:
  /// **'授权中...'**
  String get authorizing;

  /// No description provided for @bound.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已绑定'**
  String get bound;

  /// No description provided for @unbound.
  ///
  /// In zh_Hans, this message translates to:
  /// **'未绑定'**
  String get unbound;

  /// No description provided for @loading.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载中...'**
  String get loading;

  /// No description provided for @bindStatusLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'获取绑定状态失败'**
  String get bindStatusLoadFailed;

  /// No description provided for @bindBangumiHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'绑定 Bangumi 后可双向同步收藏数据'**
  String get bindBangumiHint;

  /// No description provided for @bindBangumiAccount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'绑定 Bangumi 账号'**
  String get bindBangumiAccount;

  /// No description provided for @confirmUnbind.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确认解绑'**
  String get confirmUnbind;

  /// No description provided for @unbindConfirmation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定要解绑 Bangumi 账号吗？解绑后可能影响部分功能。'**
  String get unbindConfirmation;

  /// No description provided for @confirmUnbindAction.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定解绑'**
  String get confirmUnbindAction;

  /// No description provided for @unbind.
  ///
  /// In zh_Hans, this message translates to:
  /// **'解绑'**
  String get unbind;

  /// No description provided for @bangumiBindSuccessHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'Bangumi 授权与绑定应可正常使用。'**
  String get bangumiBindSuccessHint;

  /// No description provided for @bangumiBindFailureHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'授权或绑定 Bangumi 时，建议开启 VPN 或代理后重试。'**
  String get bangumiBindFailureHint;

  /// No description provided for @version.
  ///
  /// In zh_Hans, this message translates to:
  /// **'版本 {version}'**
  String version(Object version);

  /// No description provided for @autoUpdate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自动更新'**
  String get autoUpdate;

  /// No description provided for @openSource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'开源地址'**
  String get openSource;

  /// No description provided for @unableOpenWeb.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无法打开网页'**
  String get unableOpenWeb;

  /// No description provided for @deviceUnsupportedWeb.
  ///
  /// In zh_Hans, this message translates to:
  /// **'你的设备可能不支持此功能'**
  String get deviceUnsupportedWeb;

  /// No description provided for @thanks.
  ///
  /// In zh_Hans, this message translates to:
  /// **'鸣谢'**
  String get thanks;

  /// No description provided for @privacyPolicy.
  ///
  /// In zh_Hans, this message translates to:
  /// **'隐私政策'**
  String get privacyPolicy;

  /// No description provided for @specialThanks.
  ///
  /// In zh_Hans, this message translates to:
  /// **'特别鸣谢'**
  String get specialThanks;

  /// No description provided for @thanksDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'感谢以下优秀的开源项目和技术支持，让 AnimeFlow 变得更好'**
  String get thanksDescription;

  /// No description provided for @kazumiWebViewSupport.
  ///
  /// In zh_Hans, this message translates to:
  /// **'Kazumi 项目提供的 WebView 技术支持'**
  String get kazumiWebViewSupport;

  /// No description provided for @mediaKitDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'跨平台视频播放器，支持高质量视频播放'**
  String get mediaKitDescription;

  /// No description provided for @echHttpDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提供 ECH 支持，改善图片加载体验'**
  String get echHttpDescription;

  /// No description provided for @canvasDanmakuDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕插件，提供流畅的弹幕绘制'**
  String get canvasDanmakuDescription;

  /// No description provided for @dandanplayDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提供丰富的弹幕数据源'**
  String get dandanplayDescription;

  /// No description provided for @bangumiDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提供番剧信息和用户数据同步服务'**
  String get bangumiDescription;

  /// No description provided for @anime4kDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'超分辨率技术，提升视频画质'**
  String get anime4kDescription;

  /// No description provided for @traceMoeDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提供以图识别番功能'**
  String get traceMoeDescription;

  /// No description provided for @sponsor.
  ///
  /// In zh_Hans, this message translates to:
  /// **'赞助'**
  String get sponsor;

  /// No description provided for @sponsorHeroTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'支持 AnimeFlow'**
  String get sponsorHeroTitle;

  /// No description provided for @sponsorHeroDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'AnimeFlow 始终坚持免费、开源、无广告。你的每一份支持，都会用于服务器与带宽开销、持续开发与维护，让这个项目走得更远。'**
  String get sponsorHeroDescription;

  /// No description provided for @sponsorReasonsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'你的支持用在哪里'**
  String get sponsorReasonsTitle;

  /// No description provided for @sponsorReasonsDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'服务器与带宽：番剧数据、插件与版本更新都依赖服务器和 CDN，赞助用于分担这些持续开销。\n持续开发与维护：修复问题、适配新平台，打磨播放器、弹幕和插件体验。\n保持纯粹：拒绝开屏广告、不售卖用户数据，赞助是让项目健康运转的最好方式。'**
  String get sponsorReasonsDescription;

  /// No description provided for @sponsorMethodsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'赞助方式'**
  String get sponsorMethodsTitle;

  /// No description provided for @sponsorAfdian.
  ///
  /// In zh_Hans, this message translates to:
  /// **'爱发电'**
  String get sponsorAfdian;

  /// No description provided for @sponsorAfdianDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'适合长期支持，可按月赞助，也能留下你的昵称。'**
  String get sponsorAfdianDescription;

  /// No description provided for @sponsorAlipay.
  ///
  /// In zh_Hans, this message translates to:
  /// **'支付宝'**
  String get sponsorAlipay;

  /// No description provided for @sponsorAlipayDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'扫码或转账，一次性支持，方便快捷。'**
  String get sponsorAlipayDescription;

  /// No description provided for @sponsorWechat.
  ///
  /// In zh_Hans, this message translates to:
  /// **'微信赞赏'**
  String get sponsorWechat;

  /// No description provided for @sponsorWechatDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'扫码赞赏，金额随心。'**
  String get sponsorWechatDescription;

  /// No description provided for @sponsorGithub.
  ///
  /// In zh_Hans, this message translates to:
  /// **'GitHub Sponsors'**
  String get sponsorGithub;

  /// No description provided for @sponsorGithubDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'面向开发者，支持按月赞助并展示在个人主页。'**
  String get sponsorGithubDescription;

  /// No description provided for @sponsorUnavailable.
  ///
  /// In zh_Hans, this message translates to:
  /// **'该赞助渠道即将开放，敬请期待'**
  String get sponsorUnavailable;

  /// No description provided for @sponsorFooterTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'感谢每一份支持'**
  String get sponsorFooterTitle;

  /// No description provided for @sponsorFooterDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无论金额多少，都谢谢你愿意支持 AnimeFlow ❤️ 点个 Star、帮忙宣传或反馈问题，同样是最好的支持。'**
  String get sponsorFooterDescription;

  /// No description provided for @fontRefreshFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'刷新失败：{error}'**
  String fontRefreshFailed(Object error);

  /// No description provided for @refreshFontList.
  ///
  /// In zh_Hans, this message translates to:
  /// **'刷新字体列表'**
  String get refreshFontList;

  /// No description provided for @localFonts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'本地字体'**
  String get localFonts;

  /// No description provided for @importFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'导入字体'**
  String get importFont;

  /// No description provided for @fontFormats.
  ///
  /// In zh_Hans, this message translates to:
  /// **'支持 TTF、OTF 和 TTC 文件，单个文件最大 {limit} MiB'**
  String fontFormats(int limit);

  /// No description provided for @fontTooLarge.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字体文件不能超过 {limit} MiB'**
  String fontTooLarge(int limit);

  /// No description provided for @fontImported.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字体已导入'**
  String get fontImported;

  /// No description provided for @invalidFontFile.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请选择有效的 TTF、OTF 或 TTC 字体文件'**
  String get invalidFontFile;

  /// No description provided for @fontImportFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'导入失败，请检查文件是否可读及存储空间是否充足'**
  String get fontImportFailed;

  /// No description provided for @fontLibrary.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字体库'**
  String get fontLibrary;

  /// No description provided for @currentFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前字体'**
  String get currentFont;

  /// No description provided for @currentFontPreview.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前效果'**
  String get currentFontPreview;

  /// No description provided for @onlineFonts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'在线字体'**
  String get onlineFonts;

  /// No description provided for @noDownloadedFonts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无已下载字体'**
  String get noDownloadedFonts;

  /// No description provided for @applyFontAction.
  ///
  /// In zh_Hans, this message translates to:
  /// **'应用'**
  String get applyFontAction;

  /// No description provided for @fontMirrorLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字体下载线路'**
  String get fontMirrorLabel;

  /// No description provided for @fontMirrorSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'用于字体列表、预览与下载'**
  String get fontMirrorSubtitle;

  /// No description provided for @fontDelayHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'新上架的字体可能会延迟显示'**
  String get fontDelayHint;

  /// No description provided for @fontRestartHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'如果字体效果没有完全显示请重启应用'**
  String get fontRestartHint;

  /// No description provided for @noOtherFonts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无其他可用字体'**
  String get noOtherFonts;

  /// No description provided for @downloadedOrphanFonts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'本地已下载（远程已下架）'**
  String get downloadedOrphanFonts;

  /// No description provided for @orphanFontDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'以下字体不再出现在远程仓库，但本地仍保留有字体文件。可在此处直接删除或继续应用。'**
  String get orphanFontDescription;

  /// No description provided for @fontListLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载字体列表失败'**
  String get fontListLoadFailed;

  /// No description provided for @systemFontSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'使用系统默认字体'**
  String get systemFontSubtitle;

  /// No description provided for @fontAuthorInfo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{author} · {size}'**
  String fontAuthorInfo(Object author, Object size);

  /// No description provided for @downloadFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载字体'**
  String get downloadFont;

  /// No description provided for @appliedFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已应用，点击取消使用'**
  String get appliedFont;

  /// No description provided for @applyFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'点击应用此字体'**
  String get applyFont;

  /// No description provided for @deleteDownloadedFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'删除已下载字体'**
  String get deleteDownloadedFont;

  /// No description provided for @downloadFontFailedRetry.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载失败，点击重试'**
  String get downloadFontFailedRetry;

  /// No description provided for @deleteFont.
  ///
  /// In zh_Hans, this message translates to:
  /// **'删除字体'**
  String get deleteFont;

  /// No description provided for @deleteSelectedFontConfirmation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'将删除「{fontName}」的本地文件，并恢复为系统字体，确定继续？'**
  String deleteSelectedFontConfirmation(Object fontName);

  /// No description provided for @deleteFontConfirmation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定删除「{fontName}」的本地字体文件？'**
  String deleteFontConfirmation(Object fontName);

  /// No description provided for @previewLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'预览加载失败'**
  String get previewLoadFailed;

  /// No description provided for @fontPreviewHeadline.
  ///
  /// In zh_Hans, this message translates to:
  /// **'欢迎使用 AnimeFlow'**
  String get fontPreviewHeadline;

  /// No description provided for @orphanFontAvailable.
  ///
  /// In zh_Hans, this message translates to:
  /// **'远程仓库已下架，仍可继续使用本地字体'**
  String get orphanFontAvailable;

  /// No description provided for @orphanFontMissing.
  ///
  /// In zh_Hans, this message translates to:
  /// **'本地字体文件已丢失，可在此处清理记录'**
  String get orphanFontMissing;

  /// No description provided for @confirmDelete.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确认删除'**
  String get confirmDelete;

  /// No description provided for @deleteSourceConfirmation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定要删除数据源 \"{name}\" 吗？此操作不可恢复。'**
  String deleteSourceConfirmation(Object name);

  /// No description provided for @deleteSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'删除成功'**
  String get deleteSuccess;

  /// No description provided for @deleteFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'删除失败'**
  String get deleteFailed;

  /// No description provided for @sourceDeleted.
  ///
  /// In zh_Hans, this message translates to:
  /// **'数据源 \"{name}\" 已被删除'**
  String sourceDeleted(Object name);

  /// No description provided for @sourceDeleteFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'删除数据源 \"{name}\" 时发生错误：{error}'**
  String sourceDeleteFailed(Object error, Object name);

  /// No description provided for @downloadConfig.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载配置'**
  String get downloadConfig;

  /// No description provided for @addSource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'添加数据源'**
  String get addSource;

  /// No description provided for @editSource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'编辑数据源'**
  String get editSource;

  /// No description provided for @saveFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'保存失败'**
  String get saveFailed;

  /// No description provided for @dataSaveFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'数据保存失败：{error}'**
  String dataSaveFailed(Object error);

  /// No description provided for @fieldRequired.
  ///
  /// In zh_Hans, this message translates to:
  /// **'此字段不能为空'**
  String get fieldRequired;

  /// No description provided for @versionNumber.
  ///
  /// In zh_Hans, this message translates to:
  /// **'版本号'**
  String get versionNumber;

  /// No description provided for @versionExample.
  ///
  /// In zh_Hans, this message translates to:
  /// **'如（1.0.0）'**
  String get versionExample;

  /// No description provided for @sourceName.
  ///
  /// In zh_Hans, this message translates to:
  /// **'名称'**
  String get sourceName;

  /// No description provided for @sourceNameHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'网站名称，唯一值避免与其他配置名称重复，否则将被覆盖'**
  String get sourceNameHint;

  /// No description provided for @iconLink.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图标链接'**
  String get iconLink;

  /// No description provided for @websiteLink.
  ///
  /// In zh_Hans, this message translates to:
  /// **'网站链接'**
  String get websiteLink;

  /// No description provided for @websiteLinkHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'网站主链接，避免以 / 结尾'**
  String get websiteLinkHint;

  /// No description provided for @searchLink.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索链接'**
  String get searchLink;

  /// No description provided for @searchLinkHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'用{keyword}搜索关键字，示例：https://dm.xifanacg.com/search.html?wd={keyword}'**
  String searchLinkHint(Object keyword);

  /// No description provided for @searchContentList.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索内容列表'**
  String get searchContentList;

  /// No description provided for @searchListName.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索列表名称'**
  String get searchListName;

  /// No description provided for @searchListLink.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索列表链接'**
  String get searchListLink;

  /// No description provided for @lineName.
  ///
  /// In zh_Hans, this message translates to:
  /// **'线路名称'**
  String get lineName;

  /// No description provided for @episodeList.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集列表'**
  String get episodeList;

  /// No description provided for @episode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集'**
  String get episode;

  /// No description provided for @episodeHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集链接，从剧集列表中获取的数据的 XPath'**
  String get episodeHint;

  /// No description provided for @antiCrawlerOptional.
  ///
  /// In zh_Hans, this message translates to:
  /// **'反爬 / 验证码（可选）'**
  String get antiCrawlerOptional;

  /// No description provided for @enableWebViewCaptcha.
  ///
  /// In zh_Hans, this message translates to:
  /// **'启用 WebView 验证码处理'**
  String get enableWebViewCaptcha;

  /// No description provided for @webViewCaptchaSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索触发验证码时，用 WebView 完成验证并保存 Cookie'**
  String get webViewCaptchaSubtitle;

  /// No description provided for @captchaType.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证类型'**
  String get captchaType;

  /// No description provided for @imageCaptchaManual.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片验证码（手动输入）'**
  String get imageCaptchaManual;

  /// No description provided for @autoClickCaptcha.
  ///
  /// In zh_Hans, this message translates to:
  /// **'自动点击验证按钮'**
  String get autoClickCaptcha;

  /// No description provided for @captchaImageXPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证码图片 XPath'**
  String get captchaImageXPath;

  /// No description provided for @captchaImageXPathHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'WebView 内定位验证码图片元素'**
  String get captchaImageXPathHint;

  /// No description provided for @captchaInputXPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证码输入框 XPath'**
  String get captchaInputXPath;

  /// No description provided for @captchaInputXPathHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'供用户输入验证码的 input 元素'**
  String get captchaInputXPathHint;

  /// No description provided for @submitCaptchaXPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提交验证码按钮 XPath'**
  String get submitCaptchaXPath;

  /// No description provided for @verifyButtonXPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证按钮 XPath'**
  String get verifyButtonXPath;

  /// No description provided for @submitCaptchaHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'点击后提交验证码的按钮'**
  String get submitCaptchaHint;

  /// No description provided for @autoClickCaptchaHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'检测到后自动点击的验证按钮（如「我不是机器人」）'**
  String get autoClickCaptchaHint;

  /// No description provided for @downloadSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载成功'**
  String get downloadSuccess;

  /// No description provided for @pluginDownloaded.
  ///
  /// In zh_Hans, this message translates to:
  /// **'插件 \"{name}\" 已下载'**
  String pluginDownloaded(Object name);

  /// No description provided for @pluginDownloadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载插件 \"{name}\" 时发生错误：{error}'**
  String pluginDownloadFailed(Object name, Object error);

  /// No description provided for @updateSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更新成功'**
  String get updateSuccess;

  /// No description provided for @pluginUpdated.
  ///
  /// In zh_Hans, this message translates to:
  /// **'插件 \"{name}\" 已更新到版本 {version}'**
  String pluginUpdated(Object name, Object version);

  /// No description provided for @pluginUpdateFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更新插件 \"{name}\" 时发生错误：{error}'**
  String pluginUpdateFailed(Object name, Object error);

  /// No description provided for @sharePlugin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'分享插件'**
  String get sharePlugin;

  /// No description provided for @importPlugin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'导入插件'**
  String get importPlugin;

  /// No description provided for @pluginShareFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'分享插件 \"{name}\" 失败：{error}'**
  String pluginShareFailed(Object name, Object error);

  /// No description provided for @pluginImported.
  ///
  /// In zh_Hans, this message translates to:
  /// **'插件 \"{name}\" 已导入'**
  String pluginImported(Object name);

  /// No description provided for @pluginImportFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'导入插件失败：{error}'**
  String pluginImportFailed(Object error);

  /// No description provided for @copyPlugin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'复制插件'**
  String get copyPlugin;

  /// No description provided for @importPluginFile.
  ///
  /// In zh_Hans, this message translates to:
  /// **'从 JSON 文件导入插件'**
  String get importPluginFile;

  /// No description provided for @pastePlugin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'从剪切板导入插件'**
  String get pastePlugin;

  /// No description provided for @pluginCopied.
  ///
  /// In zh_Hans, this message translates to:
  /// **'插件 \"{name}\" 已复制到剪切板'**
  String pluginCopied(Object name);

  /// No description provided for @pluginCopyFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'复制插件 \"{name}\" 失败：{error}'**
  String pluginCopyFailed(Object name, Object error);

  /// No description provided for @downloadSources.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载数据源'**
  String get downloadSources;

  /// No description provided for @downloadSourcesSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前会从 GitHub 仓库中下载数据源，注意网络环境，下拉刷新数据'**
  String get downloadSourcesSubtitle;

  /// No description provided for @useMirror.
  ///
  /// In zh_Hans, this message translates to:
  /// **'使用镜像'**
  String get useMirror;

  /// No description provided for @useMirrorSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无法直连 GitHub 时开启，通过镜像拉取插件列表'**
  String get useMirrorSubtitle;

  /// No description provided for @noDataRefresh.
  ///
  /// In zh_Hans, this message translates to:
  /// **'没有找到数据，请刷新'**
  String get noDataRefresh;

  /// No description provided for @downloaded.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已下载'**
  String get downloaded;

  /// No description provided for @updating.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更新中…'**
  String get updating;

  /// No description provided for @update.
  ///
  /// In zh_Hans, this message translates to:
  /// **'更新'**
  String get update;

  /// No description provided for @pluginVersionDate.
  ///
  /// In zh_Hans, this message translates to:
  /// **'版本：{version} - {date}'**
  String pluginVersionDate(Object version, Object date);

  /// No description provided for @collectionSyncTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏同步'**
  String get collectionSyncTitle;

  /// No description provided for @collectionSyncDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'绑定后，AnimeFlow 与 Bangumi 的收藏会双向同步'**
  String get collectionSyncDescription;

  /// No description provided for @collectionSyncHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'你发现 Bangumi 和 AnimeFlow 收藏不同步时，可以点击“同步 Bangumi 收藏”进行双向同步'**
  String get collectionSyncHint;

  /// No description provided for @collectionSyncStarted.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏同步已开始'**
  String get collectionSyncStarted;

  /// No description provided for @syncStartFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'启动同步失败'**
  String get syncStartFailed;

  /// No description provided for @refreshStatus.
  ///
  /// In zh_Hans, this message translates to:
  /// **'刷新状态'**
  String get refreshStatus;

  /// No description provided for @refreshStatusFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'刷新状态失败'**
  String get refreshStatusFailed;

  /// No description provided for @syncedItems.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已同步 {count} 条'**
  String syncedItems(Object count);

  /// No description provided for @syncInProgress.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同步进行中…'**
  String get syncInProgress;

  /// No description provided for @manualSync.
  ///
  /// In zh_Hans, this message translates to:
  /// **'手动同步'**
  String get manualSync;

  /// No description provided for @syncBangumiCollection.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同步收藏'**
  String get syncBangumiCollection;

  /// No description provided for @syncStatusLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'获取同步状态失败'**
  String get syncStatusLoadFailed;

  /// No description provided for @syncStatusIdle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'未同步'**
  String get syncStatusIdle;

  /// No description provided for @syncStatusRunning.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同步中'**
  String get syncStatusRunning;

  /// No description provided for @syncStatusSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同步完成'**
  String get syncStatusSuccess;

  /// No description provided for @syncStatusFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同步失败'**
  String get syncStatusFailed;

  /// No description provided for @introduction.
  ///
  /// In zh_Hans, this message translates to:
  /// **'简介'**
  String get introduction;

  /// No description provided for @collection.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏'**
  String get collection;

  /// No description provided for @timeline.
  ///
  /// In zh_Hans, this message translates to:
  /// **'时间线'**
  String get timeline;

  /// No description provided for @userInfoUnavailable.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无法查询到用户信息'**
  String get userInfoUnavailable;

  /// No description provided for @timelineComingSoon.
  ///
  /// In zh_Hans, this message translates to:
  /// **'时间线功能待实现'**
  String get timelineComingSoon;

  /// No description provided for @statistics.
  ///
  /// In zh_Hans, this message translates to:
  /// **'统计'**
  String get statistics;

  /// No description provided for @bio.
  ///
  /// In zh_Hans, this message translates to:
  /// **'个人简介'**
  String get bio;

  /// No description provided for @location.
  ///
  /// In zh_Hans, this message translates to:
  /// **'所在地'**
  String get location;

  /// No description provided for @website.
  ///
  /// In zh_Hans, this message translates to:
  /// **'网站'**
  String get website;

  /// No description provided for @mysteriousUser.
  ///
  /// In zh_Hans, this message translates to:
  /// **'该用户很神秘'**
  String get mysteriousUser;

  /// No description provided for @manualSearchResource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'手动搜索资源'**
  String get manualSearchResource;

  /// No description provided for @searchByAlias.
  ///
  /// In zh_Hans, this message translates to:
  /// **'使用别名搜索'**
  String get searchByAlias;

  /// No description provided for @restoreDefaultSearchKeyword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'恢复默认关键词'**
  String get restoreDefaultSearchKeyword;

  /// No description provided for @fetchingResource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在获取 {website} 的资源'**
  String fetchingResource(Object website);

  /// No description provided for @reSearchingResource.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前站点正在重新检索，请稍候片刻。'**
  String get reSearchingResource;

  /// No description provided for @resourceRequestFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{website} 请求失败'**
  String resourceRequestFailed(Object website);

  /// No description provided for @resourceNotFoundForSite.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{website} 暂未搜到资源'**
  String resourceNotFoundForSite(Object website);

  /// No description provided for @noPlayableSourceHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'没有检索到可用播放源。你可以稍后重试，或切换其他站点。'**
  String get noPlayableSourceHint;

  /// No description provided for @searchAgain.
  ///
  /// In zh_Hans, this message translates to:
  /// **'重新搜索'**
  String get searchAgain;

  /// No description provided for @unnamedLine.
  ///
  /// In zh_Hans, this message translates to:
  /// **'未命名线路'**
  String get unnamedLine;

  /// No description provided for @descending.
  ///
  /// In zh_Hans, this message translates to:
  /// **'倒序'**
  String get descending;

  /// No description provided for @ascending.
  ///
  /// In zh_Hans, this message translates to:
  /// **'升序'**
  String get ascending;

  /// No description provided for @lineFilter.
  ///
  /// In zh_Hans, this message translates to:
  /// **'线路筛选'**
  String get lineFilter;

  /// No description provided for @allLines.
  ///
  /// In zh_Hans, this message translates to:
  /// **'全部线路'**
  String get allLines;

  /// No description provided for @currentEpisodeCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前集({count})'**
  String currentEpisodeCount(Object count);

  /// No description provided for @allEpisodesCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'全集({count})'**
  String allEpisodesCount(Object count);

  /// No description provided for @noPlayableSourceForEpisode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前剧集暂无可用播放源'**
  String get noPlayableSourceForEpisode;

  /// No description provided for @episodeNotInResultsHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前选中剧集不在这些结果里。你可以切到“全部集数”手动指定资源站集数。'**
  String get episodeNotInResultsHint;

  /// No description provided for @episodeNoSourceHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前剧集没有匹配到对应播放源。'**
  String get episodeNoSourceHint;

  /// No description provided for @noSelectableEpisodes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无可选集数'**
  String get noSelectableEpisodes;

  /// No description provided for @siteNoEpisodes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前站点没有返回可用播放集数。'**
  String get siteNoEpisodes;

  /// No description provided for @videoSourceLoadFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'获取视频源失败: {error}'**
  String videoSourceLoadFailed(Object error);

  /// No description provided for @matchLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'匹配度:'**
  String get matchLabel;

  /// No description provided for @verificationSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证成功'**
  String get verificationSuccess;

  /// No description provided for @verificationRetrying.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在重新检索，请稍候…'**
  String get verificationRetrying;

  /// No description provided for @enterCaptcha.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入验证码'**
  String get enterCaptcha;

  /// No description provided for @captchaMayBeWrong.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证码可能有误，请重新输入'**
  String get captchaMayBeWrong;

  /// No description provided for @siteRequiresCaptcha.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{website} 需要验证码验证'**
  String siteRequiresCaptcha(Object website);

  /// No description provided for @verify.
  ///
  /// In zh_Hans, this message translates to:
  /// **'进行验证'**
  String get verify;

  /// No description provided for @siteAutoVerifying.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{website} 正在自动完成验证，请稍候'**
  String siteAutoVerifying(Object website);

  /// No description provided for @captchaVerification.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{website} 验证码验证'**
  String captchaVerification(Object website);

  /// No description provided for @loadingCaptchaImage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在加载验证码图片...'**
  String get loadingCaptchaImage;

  /// No description provided for @imageDecodeFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片解码失败'**
  String get imageDecodeFailed;

  /// No description provided for @episodeNumber.
  ///
  /// In zh_Hans, this message translates to:
  /// **'第{episode}集'**
  String episodeNumber(Object episode);

  /// No description provided for @watchedLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'观看{progress}'**
  String watchedLabel(Object progress);

  /// No description provided for @playEpisode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{episode}'**
  String playEpisode(Object episode);

  /// No description provided for @downloadsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载管理'**
  String get downloadsTitle;

  /// No description provided for @downloadTasksEmpty.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无下载任务'**
  String get downloadTasksEmpty;

  /// No description provided for @downloadSelectionTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载选集'**
  String get downloadSelectionTitle;

  /// No description provided for @downloadResources.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载资源'**
  String get downloadResources;

  /// No description provided for @downloadSettings.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载设置'**
  String get downloadSettings;

  /// No description provided for @downloadLocation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'资源下载位置'**
  String get downloadLocation;

  /// No description provided for @downloadLocationUnavailable.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无法获取下载位置'**
  String get downloadLocationUnavailable;

  /// No description provided for @downloadLocationSelect.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选择下载位置'**
  String get downloadLocationSelect;

  /// No description provided for @downloadLocationUnsupported.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前设备不支持自定义下载位置'**
  String get downloadLocationUnsupported;

  /// No description provided for @downloadLocationPermissionDenied.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请授予存储访问权限后再修改下载位置'**
  String get downloadLocationPermissionDenied;

  /// No description provided for @downloadLocationNotWritable.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无法写入所选目录，请选择其他下载位置'**
  String get downloadLocationNotWritable;

  /// No description provided for @downloadLocationSelectFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'修改下载位置失败，请重试'**
  String get downloadLocationSelectFailed;

  /// No description provided for @downloadDirectoryAccessLost.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载目录访问权限已失效，请在下载设置中重新选择目录并授予权限'**
  String get downloadDirectoryAccessLost;

  /// No description provided for @downloadDirectoryWriteFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载目录不可用或无法写入，请检查存储设备、剩余空间和写入权限，或在下载设置中重新选择目录'**
  String get downloadDirectoryWriteFailed;

  /// No description provided for @downloadDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同时下载弹幕'**
  String get downloadDanmaku;

  /// No description provided for @downloadDanmakuDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载完成后保存本地弹幕，失败不影响视频'**
  String get downloadDanmakuDescription;

  /// No description provided for @downloadParallelEpisodes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同时下载剧集数'**
  String get downloadParallelEpisodes;

  /// No description provided for @downloadParallelEpisodesDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同时下载的剧集数量'**
  String get downloadParallelEpisodesDescription;

  /// No description provided for @downloadParallelSegments.
  ///
  /// In zh_Hans, this message translates to:
  /// **'分片并发数'**
  String get downloadParallelSegments;

  /// No description provided for @downloadParallelSegmentsDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'单集同时下载的视频分片数量'**
  String get downloadParallelSegmentsDescription;

  /// No description provided for @downloadWithDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'含弹幕'**
  String get downloadWithDanmaku;

  /// No description provided for @downloadWithoutDanmaku.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无弹幕'**
  String get downloadWithoutDanmaku;

  /// No description provided for @expandDownloadEpisodes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'展开剧集'**
  String get expandDownloadEpisodes;

  /// No description provided for @collapseDownloadEpisodes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收起剧集'**
  String get collapseDownloadEpisodes;

  /// No description provided for @selectedEpisodesCount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已选 {count} 集'**
  String selectedEpisodesCount(Object count);

  /// No description provided for @startDownload.
  ///
  /// In zh_Hans, this message translates to:
  /// **'开始下载'**
  String get startDownload;

  /// No description provided for @resumeDownload.
  ///
  /// In zh_Hans, this message translates to:
  /// **'继续下载'**
  String get resumeDownload;

  /// No description provided for @deleteDownloadTask.
  ///
  /// In zh_Hans, this message translates to:
  /// **'删除下载任务'**
  String get deleteDownloadTask;

  /// No description provided for @deleteDownloadTaskConfirmation.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确定删除「{episode}」的下载资源吗？'**
  String deleteDownloadTaskConfirmation(Object episode);

  /// No description provided for @downloadTaskProgress.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已完成 {completed}/{total}'**
  String downloadTaskProgress(Object completed, Object total);

  /// No description provided for @queued.
  ///
  /// In zh_Hans, this message translates to:
  /// **'排队中'**
  String get queued;

  /// No description provided for @downloadResolving.
  ///
  /// In zh_Hans, this message translates to:
  /// **'解析中'**
  String get downloadResolving;

  /// No description provided for @downloadDownloadingStatus.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载中'**
  String get downloadDownloadingStatus;

  /// No description provided for @downloadCompletedStatus.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已完成'**
  String get downloadCompletedStatus;

  /// No description provided for @downloadFailedStatus.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已失败'**
  String get downloadFailedStatus;

  /// No description provided for @resetPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'重置密码'**
  String get resetPassword;

  /// No description provided for @newPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'新密码'**
  String get newPassword;

  /// No description provided for @backToLogin.
  ///
  /// In zh_Hans, this message translates to:
  /// **'返回登录'**
  String get backToLogin;

  /// No description provided for @resetPasswordDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'通过邮箱验证码重置登录密码，每个邮箱每天仅可重置一次'**
  String get resetPasswordDescription;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In zh_Hans, this message translates to:
  /// **'密码重置成功，请使用新密码登录'**
  String get passwordResetSuccess;

  /// No description provided for @enterNewPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请输入新密码'**
  String get enterNewPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'确认新密码'**
  String get confirmNewPassword;

  /// No description provided for @enterConfirmNewPassword.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请再次输入新密码'**
  String get enterConfirmNewPassword;

  /// No description provided for @sendEmailCode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'发送验证码'**
  String get sendEmailCode;

  /// No description provided for @enterGraphicCaptchaCode.
  ///
  /// In zh_Hans, this message translates to:
  /// **'输入6位验证码'**
  String get enterGraphicCaptchaCode;

  /// No description provided for @downloadNotificationTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'AnimeFlow 下载'**
  String get downloadNotificationTitle;

  /// No description provided for @downloadNotificationStatus.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在下载 {active} 个任务 · 已完成 {completed}/{total} · {speed}'**
  String downloadNotificationStatus(Object active, Object completed, Object total, Object speed);

  /// No description provided for @downloadPauseAll.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂停全部'**
  String get downloadPauseAll;

  /// No description provided for @downloadSizeProgress.
  ///
  /// In zh_Hans, this message translates to:
  /// **'{downloaded} / {total}'**
  String downloadSizeProgress(Object downloaded, Object total);

  /// No description provided for @playerKernel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放器内核'**
  String get playerKernel;

  /// No description provided for @selectPlayerKernel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选择播放器内核'**
  String get selectPlayerKernel;

  /// No description provided for @playerKernelTroubleshootingHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放页无法播放或发生闪退时，可尝试切换播放器内核'**
  String get playerKernelTroubleshootingHint;

  /// No description provided for @playerKernelSwitchFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放器内核切换失败'**
  String get playerKernelSwitchFailed;

  /// No description provided for @playerKernelMpv.
  ///
  /// In zh_Hans, this message translates to:
  /// **'Mpv'**
  String get playerKernelMpv;

  /// No description provided for @playerKernelMdk.
  ///
  /// In zh_Hans, this message translates to:
  /// **'MDK'**
  String get playerKernelMdk;

  /// No description provided for @hardwareDecoding.
  ///
  /// In zh_Hans, this message translates to:
  /// **'硬件解码'**
  String get hardwareDecoding;

  /// No description provided for @hardwareDecodingHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'优先使用硬件解码；切换后会重新加载当前视频。'**
  String get hardwareDecodingHint;

  /// No description provided for @hardwareDecodingFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'切换解码模式失败'**
  String get hardwareDecodingFailed;

  /// No description provided for @danmakuWaitingForVideo.
  ///
  /// In zh_Hans, this message translates to:
  /// **'等待视频加载完毕...'**
  String get danmakuWaitingForVideo;

  /// No description provided for @danmakuLoading.
  ///
  /// In zh_Hans, this message translates to:
  /// **'弹幕加载中…'**
  String get danmakuLoading;

  /// No description provided for @danmakuSwitching.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在切换弹幕…'**
  String get danmakuSwitching;

  /// No description provided for @collectionSaved.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏已保存'**
  String get collectionSaved;

  /// No description provided for @collectionSavedLocally.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏已保存，暂未同步到 Bangumi'**
  String get collectionSavedLocally;

  /// No description provided for @collectionSavedPending.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏已保存，等待同步到 Bangumi，服务端将自动重试'**
  String get collectionSavedPending;

  /// No description provided for @collectionSavedAuthRequired.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏已保存，但尚未同步到 Bangumi；请重新授权后再试'**
  String get collectionSavedAuthRequired;

  /// No description provided for @collectionSavedConflict.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏已保存，但与 Bangumi 数据存在冲突，自动同步已暂停'**
  String get collectionSavedConflict;

  /// No description provided for @collectionSavedSynced.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏已保存并同步到 Bangumi'**
  String get collectionSavedSynced;

  /// No description provided for @collectionSelectType.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请选择收藏分类'**
  String get collectionSelectType;

  /// No description provided for @syncConflictsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'处理收藏分类冲突'**
  String get syncConflictsTitle;

  /// No description provided for @syncPendingSummary.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏同步：{conflicts} 条冲突，{failed} 条失败'**
  String syncPendingSummary(int conflicts, int failed);

  /// No description provided for @syncConflictSides.
  ///
  /// In zh_Hans, this message translates to:
  /// **'AnimeFlow：{local} · Bangumi：{remote}'**
  String syncConflictSides(String local, String remote);

  /// No description provided for @syncUseLocal.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已加载条目采用 AnimeFlow'**
  String get syncUseLocal;

  /// No description provided for @syncUseRemote.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已加载条目采用 Bangumi'**
  String get syncUseRemote;

  /// No description provided for @syncSubmitSelected.
  ///
  /// In zh_Hans, this message translates to:
  /// **'提交已选 {count} 项'**
  String syncSubmitSelected(int count);

  /// No description provided for @syncLoadMore.
  ///
  /// In zh_Hans, this message translates to:
  /// **'加载更多冲突'**
  String get syncLoadMore;

  /// No description provided for @syncNoConflicts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'当前没有待选择的冲突'**
  String get syncNoConflicts;

  /// No description provided for @syncAccepted.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选择已接收，后台正在处理。可关闭此窗口，稍后查看结果。'**
  String get syncAccepted;

  /// No description provided for @syncResolveFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'部分选择可能已接收。请刷新核对；变化的条目需重新选择。'**
  String get syncResolveFailed;

  /// No description provided for @syncRefreshRequired.
  ///
  /// In zh_Hans, this message translates to:
  /// **'刷新后继续处理'**
  String get syncRefreshRequired;

  /// No description provided for @syncWaitingConflict.
  ///
  /// In zh_Hans, this message translates to:
  /// **'等待处理冲突'**
  String get syncWaitingConflict;

  /// No description provided for @syncPartialFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'部分失败'**
  String get syncPartialFailed;

  /// No description provided for @syncCancelled.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已取消'**
  String get syncCancelled;

  /// No description provided for @syncUnknown.
  ///
  /// In zh_Hans, this message translates to:
  /// **'未知状态，请刷新'**
  String get syncUnknown;

  /// No description provided for @syncRetryMessage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'同步暂时失败，服务端会自动重试。恢复后继续检查冲突。'**
  String get syncRetryMessage;

  /// No description provided for @syncBindingChanged.
  ///
  /// In zh_Hans, this message translates to:
  /// **'账号或 Bangumi 绑定已变更，请关闭后重新打开。'**
  String get syncBindingChanged;

  /// No description provided for @syncOpenConflicts.
  ///
  /// In zh_Hans, this message translates to:
  /// **'处理冲突'**
  String get syncOpenConflicts;

  /// No description provided for @syncSubject.
  ///
  /// In zh_Hans, this message translates to:
  /// **'条目 {id}'**
  String syncSubject(int id);

  /// No description provided for @sectionBasic.
  ///
  /// In zh_Hans, this message translates to:
  /// **'基础信息'**
  String get sectionBasic;

  /// No description provided for @sectionSearch.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索配置'**
  String get sectionSearch;

  /// No description provided for @sectionChapter.
  ///
  /// In zh_Hans, this message translates to:
  /// **'章节配置'**
  String get sectionChapter;

  /// No description provided for @searchModeLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索模式'**
  String get searchModeLabel;

  /// No description provided for @chapterModeLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'章节模式'**
  String get chapterModeLabel;

  /// No description provided for @requestMethod.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请求方法'**
  String get requestMethod;

  /// No description provided for @requestUrl.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请求地址'**
  String get requestUrl;

  /// No description provided for @requestHeaders.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请求头（JSON）'**
  String get requestHeaders;

  /// No description provided for @requestQuery.
  ///
  /// In zh_Hans, this message translates to:
  /// **'查询参数（JSON）'**
  String get requestQuery;

  /// No description provided for @requestBodyType.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请求体类型'**
  String get requestBodyType;

  /// No description provided for @requestBody.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请求体（JSON）'**
  String get requestBody;

  /// No description provided for @bodyTypeNone.
  ///
  /// In zh_Hans, this message translates to:
  /// **'无'**
  String get bodyTypeNone;

  /// No description provided for @bodyTypeJson.
  ///
  /// In zh_Hans, this message translates to:
  /// **'JSON'**
  String get bodyTypeJson;

  /// No description provided for @bodyTypeForm.
  ///
  /// In zh_Hans, this message translates to:
  /// **'表单'**
  String get bodyTypeForm;

  /// No description provided for @apiListPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'搜索结果列表 JSONPath'**
  String get apiListPath;

  /// No description provided for @apiNamePath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'名称 JSONPath'**
  String get apiNamePath;

  /// No description provided for @apiSourcePath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'链接 JSONPath'**
  String get apiSourcePath;

  /// No description provided for @chapterFormat.
  ///
  /// In zh_Hans, this message translates to:
  /// **'响应格式'**
  String get chapterFormat;

  /// No description provided for @chapterFormatNested.
  ///
  /// In zh_Hans, this message translates to:
  /// **'嵌套结构'**
  String get chapterFormatNested;

  /// No description provided for @chapterFormatDelimited.
  ///
  /// In zh_Hans, this message translates to:
  /// **'分隔符字符串'**
  String get chapterFormatDelimited;

  /// No description provided for @apiRoadsPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'线路列表 JSONPath'**
  String get apiRoadsPath;

  /// No description provided for @apiRoadNamePath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'线路名称 JSONPath'**
  String get apiRoadNamePath;

  /// No description provided for @apiEpisodesPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集列表 JSONPath'**
  String get apiEpisodesPath;

  /// No description provided for @apiEpisodeNamePath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集名称 JSONPath'**
  String get apiEpisodeNamePath;

  /// No description provided for @apiEpisodeUrlPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集地址 JSONPath'**
  String get apiEpisodeUrlPath;

  /// No description provided for @apiRoadNamesPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'线路名称字段 JSONPath'**
  String get apiRoadNamesPath;

  /// No description provided for @apiRoadEpisodesPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集内容字段 JSONPath'**
  String get apiRoadEpisodesPath;

  /// No description provided for @apiRoadSeparator.
  ///
  /// In zh_Hans, this message translates to:
  /// **'线路分隔符'**
  String get apiRoadSeparator;

  /// No description provided for @apiEpisodeSeparator.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集分隔符'**
  String get apiEpisodeSeparator;

  /// No description provided for @apiFieldSeparator.
  ///
  /// In zh_Hans, this message translates to:
  /// **'字段分隔符'**
  String get apiFieldSeparator;

  /// No description provided for @sectionPlayback.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放配置'**
  String get sectionPlayback;

  /// No description provided for @playbackModeLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放模式'**
  String get playbackModeLabel;

  /// No description provided for @playbackUrlPath.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放地址 JSONPath'**
  String get playbackUrlPath;

  /// No description provided for @playbackRoadVariables.
  ///
  /// In zh_Hans, this message translates to:
  /// **'线路变量（JSON）'**
  String get playbackRoadVariables;

  /// No description provided for @playbackEpisodeVariables.
  ///
  /// In zh_Hans, this message translates to:
  /// **'剧集变量（JSON）'**
  String get playbackEpisodeVariables;

  /// No description provided for @apiVariables.
  ///
  /// In zh_Hans, this message translates to:
  /// **'变量（JSON）'**
  String get apiVariables;

  /// No description provided for @apiEpisodePage.
  ///
  /// In zh_Hans, this message translates to:
  /// **'启用播放页模板'**
  String get apiEpisodePage;

  /// No description provided for @apiEpisodePageUrl.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放页地址模板'**
  String get apiEpisodePageUrl;

  /// No description provided for @apiEpisodePageQuery.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放页查询参数（JSON）'**
  String get apiEpisodePageQuery;

  /// No description provided for @captchaDetectType.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证页检测方式'**
  String get captchaDetectType;

  /// No description provided for @captchaDetectValue.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证页检测内容'**
  String get captchaDetectValue;

  /// No description provided for @captchaPageUrl.
  ///
  /// In zh_Hans, this message translates to:
  /// **'验证页地址'**
  String get captchaPageUrl;

  /// No description provided for @captchaDetectText.
  ///
  /// In zh_Hans, this message translates to:
  /// **'文本'**
  String get captchaDetectText;

  /// No description provided for @captchaDetectRegex.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正则'**
  String get captchaDetectRegex;

  /// No description provided for @invalidJsonFormat.
  ///
  /// In zh_Hans, this message translates to:
  /// **'JSON 格式不正确'**
  String get invalidJsonFormat;

  /// No description provided for @pluginRequiresNewerClient.
  ///
  /// In zh_Hans, this message translates to:
  /// **'插件 \"{name}\" 需要更新 AnimeFlow 后才能使用'**
  String pluginRequiresNewerClient(Object name);

  /// No description provided for @pluginNeedsNewerClient.
  ///
  /// In zh_Hans, this message translates to:
  /// **'需要更新客户端'**
  String get pluginNeedsNewerClient;

  /// No description provided for @voiceActorsTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'声优'**
  String get voiceActorsTitle;

  /// No description provided for @noVoiceActors.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无声优信息'**
  String get noVoiceActors;

  /// No description provided for @voiceActorCareers.
  ///
  /// In zh_Hans, this message translates to:
  /// **'职业：{careers}'**
  String voiceActorCareers(String careers);

  /// No description provided for @voiceActorCareerSeiyu.
  ///
  /// In zh_Hans, this message translates to:
  /// **'声优'**
  String get voiceActorCareerSeiyu;

  /// No description provided for @voiceActorCareerActor.
  ///
  /// In zh_Hans, this message translates to:
  /// **'演员'**
  String get voiceActorCareerActor;

  /// No description provided for @voiceActorCareerArtist.
  ///
  /// In zh_Hans, this message translates to:
  /// **'艺人'**
  String get voiceActorCareerArtist;

  /// No description provided for @clearImageCache.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清除图片缓存'**
  String get clearImageCache;

  /// No description provided for @clearImageCacheTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清除图片缓存？'**
  String get clearImageCacheTitle;

  /// No description provided for @clearImageCacheDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片会在下次加载时重新下载。视频、记录和设置不会删除。'**
  String get clearImageCacheDescription;

  /// No description provided for @imageCacheCalculating.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在统计…'**
  String get imageCacheCalculating;

  /// No description provided for @imageCacheClearing.
  ///
  /// In zh_Hans, this message translates to:
  /// **'正在清除…'**
  String get imageCacheClearing;

  /// No description provided for @imageCacheSizeFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'统计失败，请重试'**
  String get imageCacheSizeFailed;

  /// No description provided for @imageCacheCleared.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片缓存已清除'**
  String get imageCacheCleared;

  /// No description provided for @imageCacheClearFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清除失败，请稍后重试'**
  String get imageCacheClearFailed;

  /// No description provided for @popularAnimeUpdateAvailable.
  ///
  /// In zh_Hans, this message translates to:
  /// **'热门动画有更新，点击刷新'**
  String get popularAnimeUpdateAvailable;

  /// No description provided for @cacheUsageTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'缓存总大小'**
  String get cacheUsageTitle;

  /// No description provided for @imageCacheLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'图片'**
  String get imageCacheLabel;

  /// No description provided for @animeInfoCacheLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'条目详情'**
  String get animeInfoCacheLabel;

  /// No description provided for @userDataCacheLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'用户数据'**
  String get userDataCacheLabel;

  /// No description provided for @cacheSelectAll.
  ///
  /// In zh_Hans, this message translates to:
  /// **'全选'**
  String get cacheSelectAll;

  /// No description provided for @cacheDeselectAll.
  ///
  /// In zh_Hans, this message translates to:
  /// **'取消全选'**
  String get cacheDeselectAll;

  /// No description provided for @cacheSelectedSize.
  ///
  /// In zh_Hans, this message translates to:
  /// **'已选缓存'**
  String get cacheSelectedSize;

  /// No description provided for @clearSelectedCache.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清理所选'**
  String get clearSelectedCache;

  /// No description provided for @clearSelectedCacheTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'清理所选缓存？'**
  String get clearSelectedCacheTitle;

  /// No description provided for @clearSelectedCacheDescription.
  ///
  /// In zh_Hans, this message translates to:
  /// **'缓存会在下次使用时重新加载。下载的视频、观看记录和设置会保留。'**
  String get clearSelectedCacheDescription;

  /// No description provided for @selectedCacheCleared.
  ///
  /// In zh_Hans, this message translates to:
  /// **'所选缓存已清理'**
  String get selectedCacheCleared;

  /// No description provided for @selectedCacheClearFailed.
  ///
  /// In zh_Hans, this message translates to:
  /// **'部分缓存清理失败，请重试'**
  String get selectedCacheClearFailed;

  /// No description provided for @rulesMirrorLabel.
  ///
  /// In zh_Hans, this message translates to:
  /// **'规则下载线路'**
  String get rulesMirrorLabel;

  /// No description provided for @rulesMirrorSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'用于规则列表、下载与更新'**
  String get rulesMirrorSubtitle;

  /// No description provided for @updateDownloadRoute.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载线路'**
  String get updateDownloadRoute;

  /// No description provided for @updateDownloadRouteHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'您可以在下方选择下载线路'**
  String get updateDownloadRouteHint;

  /// No description provided for @updatesHeroTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'每一次更新，\n都让体验更进一步。'**
  String get updatesHeroTitle;

  /// No description provided for @updatesHeroSubtitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'查看 AnimeFlow 的版本记录与改进'**
  String get updatesHeroSubtitle;

  /// No description provided for @latest.
  ///
  /// In zh_Hans, this message translates to:
  /// **'最新'**
  String get latest;

  /// No description provided for @updatesHistory.
  ///
  /// In zh_Hans, this message translates to:
  /// **'历史版本'**
  String get updatesHistory;

  /// No description provided for @updatesScrollHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'向下滚动查看更多'**
  String get updatesScrollHint;

  /// No description provided for @updatesErrorTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂时无法获取更新'**
  String get updatesErrorTitle;

  /// No description provided for @updatesErrorHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'请检查网络连接，然后重试'**
  String get updatesErrorHint;

  /// No description provided for @updatesEmptyTitle.
  ///
  /// In zh_Hans, this message translates to:
  /// **'还没有更新记录'**
  String get updatesEmptyTitle;

  /// No description provided for @updatesEmptyHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'有新版本时，更新信息会显示在这里'**
  String get updatesEmptyHint;

  /// No description provided for @updatesNoNotes.
  ///
  /// In zh_Hans, this message translates to:
  /// **'暂无更新说明'**
  String get updatesNoNotes;

  /// No description provided for @updatesViewGithub.
  ///
  /// In zh_Hans, this message translates to:
  /// **'查看 GitHub 版本'**
  String get updatesViewGithub;

  /// No description provided for @introWelcome.
  ///
  /// In zh_Hans, this message translates to:
  /// **'今天，追哪部？'**
  String get introWelcome;

  /// No description provided for @introAbout.
  ///
  /// In zh_Hans, this message translates to:
  /// **'在 AnimeFlow 看每周新番，收藏想看的作品。下次打开，从上次停下的地方接着看。'**
  String get introAbout;

  /// No description provided for @introStationWelcome.
  ///
  /// In zh_Hans, this message translates to:
  /// **'欢迎'**
  String get introStationWelcome;

  /// No description provided for @introStationSources.
  ///
  /// In zh_Hans, this message translates to:
  /// **'播放源'**
  String get introStationSources;

  /// No description provided for @introStationAccount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'账号'**
  String get introStationAccount;

  /// No description provided for @introWatchlist.
  ///
  /// In zh_Hans, this message translates to:
  /// **'收藏清单'**
  String get introWatchlist;

  /// No description provided for @introResume.
  ///
  /// In zh_Hans, this message translates to:
  /// **'接着看'**
  String get introResume;

  /// No description provided for @introScheduleHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'按播出日期，看看今天有哪些新番更新。'**
  String get introScheduleHint;

  /// No description provided for @introWatchlistHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'遇到想看的作品，先收进清单。'**
  String get introWatchlistHint;

  /// No description provided for @introResumeHint.
  ///
  /// In zh_Hans, this message translates to:
  /// **'再次打开剧集，从上次停下的地方继续。'**
  String get introResumeHint;

  /// No description provided for @introStart.
  ///
  /// In zh_Hans, this message translates to:
  /// **'开始使用'**
  String get introStart;

  /// No description provided for @introRules.
  ///
  /// In zh_Hans, this message translates to:
  /// **'选几个常看的站点'**
  String get introRules;

  /// No description provided for @introRulesBody.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下载对应规则后，就能从这些站点查找剧集。也可以稍后在设置里添加。'**
  String get introRulesBody;

  /// No description provided for @introNoRules.
  ///
  /// In zh_Hans, this message translates to:
  /// **'还没下载规则'**
  String get introNoRules;

  /// No description provided for @introNoRulesBody.
  ///
  /// In zh_Hans, this message translates to:
  /// **'至少需要一条规则才能查找可播放的剧集。你也可以稍后在设置里添加规则。'**
  String get introNoRulesBody;

  /// No description provided for @introRulesLater.
  ///
  /// In zh_Hans, this message translates to:
  /// **'稍后下载'**
  String get introRulesLater;

  /// No description provided for @introChooseRules.
  ///
  /// In zh_Hans, this message translates to:
  /// **'返回选择'**
  String get introChooseRules;

  /// No description provided for @introNext.
  ///
  /// In zh_Hans, this message translates to:
  /// **'下一步'**
  String get introNext;

  /// No description provided for @introAccount.
  ///
  /// In zh_Hans, this message translates to:
  /// **'带上你的追番清单'**
  String get introAccount;

  /// No description provided for @introAccountBody.
  ///
  /// In zh_Hans, this message translates to:
  /// **'登录后可以在不同设备上同步收藏。想先看看？游客也能直接看番。'**
  String get introAccountBody;

  /// No description provided for @introGuest.
  ///
  /// In zh_Hans, this message translates to:
  /// **'以游客身份进入'**
  String get introGuest;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script+country codes are specified.
  switch (locale.toString()) {
    case 'zh_Hant_HK':
      return AppLocalizationsZhHantHk();
    case 'zh_Hant_TW':
      return AppLocalizationsZhHantTw();
  }

  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
