// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get introExit => '退出';

  @override
  String get upscaleTitle => '超分辨率';

  @override
  String get upscaleLightweight => '轻量档';

  @override
  String get upscaleEfficiency => '效率档';

  @override
  String get upscaleQuality => '质量档';

  @override
  String get upscaleLowPower => '低功耗';

  @override
  String get pressBackAgainToExit => '再按一次返回键退出应用';

  @override
  String get defaultCollectionCategory => '默认收藏分类';

  @override
  String get defaultCollectionCategoryDescription => '选择打开我的收藏时展示的分类。';

  @override
  String get pageSettings => '页面设置';

  @override
  String get startupPage => '启动默认页面';

  @override
  String get startupPageDescription => '选择应用启动时默认展示的页面，下次启动时生效。';

  @override
  String get wallpaperImageSize => '图片尺寸';

  @override
  String get wallpaperBackdrop => '横向剧照';

  @override
  String get wallpaperPoster => '竖向海报';

  @override
  String wallpaperImageCount(int count) {
    return '共 $count 张图片';
  }

  @override
  String get favoriteWallpapers => '收藏壁纸';

  @override
  String get favoriteWallpapersSubtitle => '把喜欢的画面，留在这里。';

  @override
  String favoriteWallpapersCount(int count) {
    return '$count 个番剧';
  }

  @override
  String get favoriteWallpapersEmpty => '还没有收藏的壁纸';

  @override
  String favoriteWallpapersRemoveConfirm(String name) {
    return '确定取消收藏「$name」吗？';
  }

  @override
  String get favoriteWallpapersEmptyHint => '在壁纸详情中收藏喜欢的画面';

  @override
  String get favoriteWallpapersExplore => '去发现';

  @override
  String get favoriteWallpapersLoadMore => '加载更多';

  @override
  String get wallpaperDownload => '下载壁纸';

  @override
  String get wallpaperShare => '分享';

  @override
  String get wallpaperCopyLink => '复制链接';

  @override
  String get wallpaperMore => '更多壁纸';

  @override
  String get wallpaperViewAnime => '查看番剧';

  @override
  String get wallpaperPrevious => '上一张';

  @override
  String get wallpaperNext => '下一张';

  @override
  String wallpaperThumbnail(int index) {
    return '第 $index 张图片';
  }

  @override
  String get wallpaperActionFailed => '操作失败，请重试';

  @override
  String get wallpapers => '壁纸';

  @override
  String get changePassword => '修改密码';

  @override
  String get oldPassword => '旧密码';

  @override
  String get enterOldPassword => '请输入旧密码';

  @override
  String get changePasswordDescription => '修改成功后，所有设备的登录会话都会失效，请使用新密码重新登录。';

  @override
  String get passwordChangeSuccess => '密码修改成功，请使用新密码重新登录';

  @override
  String get passwordChangeFailed => '修改密码失败，请重试';

  @override
  String get generalSettingsTitle => '通用设置';

  @override
  String get languageLabel => '语言';

  @override
  String get echImageLoading => 'ECH 图片加载优化';

  @override
  String get echImageLoadingDescription => '通过 ECH 访问已配置域名的图片';

  @override
  String get echImageRoute => 'ECH 图片连接';

  @override
  String get echImageRouteHint => '添加需要通过 ECH 访问的图片域名。每个域名可分别配置固定 IP，留空时使用 DNS 解析。域名需发布可用的 ECH 配置。';

  @override
  String get echImageAddHost => '添加域名';

  @override
  String get echImageDuplicateHost => '域名不能重复';

  @override
  String get echImageHost => '图片域名';

  @override
  String get echImageFixedIp => '固定 IP';

  @override
  String get echImageAddIp => '添加 IP';

  @override
  String get echImageSave => '保存';

  @override
  String get echImageRestoreDefaults => '恢复默认值';

  @override
  String get echImageRestartRequired => '更改将在重启应用后生效。';

  @override
  String get echImageAutomaticIp => '自动解析 IP';

  @override
  String get echImageInvalidHost => '请输入有效域名，不含协议或路径';

  @override
  String get echImageIpRequired => 'IP 不能为空';

  @override
  String get echImageInvalidIp => '请输入有效的 IPv4 或 IPv6 地址';

  @override
  String get selectLanguageTooltip => '选择语言';

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get traditionalChineseTaiwan => '繁體中文（台灣）';

  @override
  String get traditionalChineseHongKong => '繁體中文（香港）';

  @override
  String get englishLanguage => 'English';

  @override
  String get recommend => '推荐';

  @override
  String get mine => '我的';

  @override
  String get anime => '动漫';

  @override
  String get community => '社区';

  @override
  String get searchAnimeHint => '搜索动漫番剧...';

  @override
  String get viewMore => '查看更多';

  @override
  String watchedProgress(Object episode, Object progress) {
    return '看到$episode话 $progress';
  }

  @override
  String get popularAnimeTitle => '热门动画';

  @override
  String get fitAuto => '自动填充';

  @override
  String get fitCrop => '裁剪填充';

  @override
  String get fitStretch => '拉伸填充';

  @override
  String get buffering => '正在缓冲...';

  @override
  String get loadFailed => '加载失败';

  @override
  String get updateAvailable => '有版本更新';

  @override
  String get disableAutoUpdate => '取消自动更新';

  @override
  String get updateLater => '稍后更新';

  @override
  String get cancelDownload => '取消下载';

  @override
  String get updateNow => '立即更新';

  @override
  String get updateDownloadHint => '安装包会在 GitHub 仓库中下载，国内网络速度较慢，请使用代理改善网络';

  @override
  String get downloading => '正在下载...';

  @override
  String get selectDownloadSource => '请选择下载地址:';

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get checkingForUpdates => '正在检查更新…';

  @override
  String get latestVersion => '当前为最新版本';

  @override
  String get downloadFailed => '下载失败';

  @override
  String updateDownloadFailed(Object error) {
    return '更新下载失败: $error';
  }

  @override
  String get downloadCancelled => '下载已取消';

  @override
  String get downloadCancelledMessage => '已取消下载';

  @override
  String get downloadComplete => '下载完成';

  @override
  String get packageDownloaded => '安装包已下载完成';

  @override
  String get openFailed => '打开失败';

  @override
  String openFileManagerFailed(Object error) {
    return '无法打开文件管理器: $error';
  }

  @override
  String get openPackageFolder => '打开安装包文件夹';

  @override
  String get openSourceLicense => '开源协议';

  @override
  String get noLicenseInfo => '暂无许可证信息';

  @override
  String get reload => '重新加载';

  @override
  String get todayBroadcast => '今日放送';

  @override
  String get animeScheduleTitle => '新番时间表';

  @override
  String get back => '返回';

  @override
  String get monday => '周一';

  @override
  String get tuesday => '周二';

  @override
  String get wednesday => '周三';

  @override
  String get thursday => '周四';

  @override
  String get friday => '周五';

  @override
  String get saturday => '周六';

  @override
  String get sunday => '周日';

  @override
  String releaseCount(Object count) {
    return '$count部';
  }

  @override
  String noUpdatesOnWeekday(Object weekday) {
    return '$weekday无番剧更新';
  }

  @override
  String get animeCount => '番剧数量';

  @override
  String get totalWatchers => '总观看人数';

  @override
  String get communityOnlineTitle => '社区在线';

  @override
  String get communityOnlineSubtitle => '因为热爱而相聚 · 与更多同好一起看番';

  @override
  String get communityOnlineVersionNotice => '社区在线仅展示 2.6.0+版本 的在线用户';

  @override
  String get communityConnectionConnected => '已连接 · 实时更新';

  @override
  String get communityConnectionConnecting => '连接中';

  @override
  String get communityConnectionReconnecting => '重连中';

  @override
  String get communityConnectionError => '连接失败';

  @override
  String get communityConnectionDisconnected => '未连接';

  @override
  String get communityConnectionRetry => '重试连接';

  @override
  String get watchingAnimeTitle => '正在观看的番剧';

  @override
  String watchingAnimeSummary(Object count, Object viewers) {
    return '共 $count 部 · $viewers 人正在观看';
  }

  @override
  String communityOnlineSummary(Object total, Object anonymous, Object loggedIn) {
    return '总在线 $total 人 · 匿名 $anonymous · 登录 $loggedIn';
  }

  @override
  String get totalOnlineUsers => '总人数';

  @override
  String get anonymousUsers => '匿名';

  @override
  String get loggedInUsers => '登录';

  @override
  String watchingPeople(Object count) {
    return '$count 人在看';
  }

  @override
  String get noUsersWatchingAnime => '当前还没有用户在观看番剧';

  @override
  String get averageRating => '平均评分';

  @override
  String calendarSummary(Object weekday, Object releases, Object viewers) {
    return '周$weekday上映$releases部,总$viewers人收看';
  }

  @override
  String get noUpdatesToday => '今日无番剧更新';

  @override
  String get forumUnderConstruction => '施工中...';

  @override
  String get rankingTitle => '排行榜';

  @override
  String get allYears => '全部年份';

  @override
  String get allMonths => '全部月份';

  @override
  String get all => '全部';

  @override
  String yearSuffix(Object year) {
    return '$year年';
  }

  @override
  String monthSuffix(Object month) {
    return '$month月';
  }

  @override
  String get sortRank => '排名';

  @override
  String get sortTrends => '热门';

  @override
  String get sortDate => '日期';

  @override
  String get filter => '筛选';

  @override
  String get resetFilters => '重置';

  @override
  String get filterWallpapers => '筛选壁纸';

  @override
  String get sortLabel => '排序方式';

  @override
  String get wallpaperKeywordHint => '输入番剧关键词';

  @override
  String get rankingEnd => '到底了';

  @override
  String rankingLoadFailed(Object error) {
    return '加载失败: $error';
  }

  @override
  String get retry => '重试';

  @override
  String get tagsTitle => '标签';

  @override
  String get detailsTitle => '详情';

  @override
  String get charactersTitle => '角色';

  @override
  String get charactersLoadFailed => '加载角色信息失败';

  @override
  String get noCharacters => '暂无角色信息';

  @override
  String get characterWorks => '出演';

  @override
  String get backToTop => '返回顶部';

  @override
  String get noComments => '暂无吐槽';

  @override
  String get characterWorksLoadFailed => '加载出演作品失败';

  @override
  String get noCharacterWorks => '暂无出演作品';

  @override
  String get viewDetails => '查看详情';

  @override
  String get producersTitle => '制作人';

  @override
  String get relatedTitle => '关联条目';

  @override
  String get commentsTitle => '吐槽';

  @override
  String episodeCount(Object count) {
    return '全$count话';
  }

  @override
  String get confirmAllWatched => '确认全部已看';

  @override
  String get confirmAllWatchedMessage => '确定将该番剧的全部剧集标记为已看吗？';

  @override
  String get markAllWatchedSuccess => '已将全部剧集标记为已看';

  @override
  String loadedEpisodes(Object count) {
    return '已加载 $count 集';
  }

  @override
  String get allWatched => '全部已看';

  @override
  String yourRating(Object rating) {
    return '你的评分:$rating';
  }

  @override
  String ratingCount(Object count) {
    return '($count)人评分';
  }

  @override
  String collectionCount(Object count) {
    return '$count收藏/';
  }

  @override
  String watchingCount(Object count) {
    return '$count在看/';
  }

  @override
  String droppedCount(Object count) {
    return '$count抛弃';
  }

  @override
  String get pleaseLogin => '请先登录';

  @override
  String get loginBeforeDanmaku => '请先登录后再发送弹幕';

  @override
  String get tip => '提示';

  @override
  String get danmakuSent => '弹幕发送成功';

  @override
  String get danmakuUnsupported => '当前状态不支持发送弹幕';

  @override
  String get episodeSelection => '选集';

  @override
  String get subjectStillsTitle => '预览图';

  @override
  String get switchToList => '切换到列表';

  @override
  String get switchToGrid => '切换到网格';

  @override
  String get fetchingEpisodes => '正在获取剧集...';

  @override
  String get episodeLoadFailed => '剧集获取失败';

  @override
  String get noEpisodeData => '暂无章节数据';

  @override
  String get updatedProgress => '已更新观看进度';

  @override
  String get updateFailed => '更新失败';

  @override
  String commentCount(Object count) {
    return '评论数 $count';
  }

  @override
  String get commentLoadFailed => '评论加载失败';

  @override
  String get defaultSort => '默认';

  @override
  String get commentsAction => '评论';

  @override
  String get danmakuSource => '弹幕源:';

  @override
  String totalDanmaku(Object count) {
    return '总装填($count)条弹幕';
  }

  @override
  String get switchDanmaku => '切换弹幕';

  @override
  String get enterTitle => '请输入标题';

  @override
  String get searchResults => '搜索结果:';

  @override
  String get cancel => '取消';

  @override
  String get submit => '提交';

  @override
  String get noDanmakuEpisodes => '暂无剧集数据';

  @override
  String get close => '关闭';

  @override
  String get videoSource => '数据源';

  @override
  String get autoSelectingResource => '自动选择资源中';

  @override
  String get switchSource => '切换源';

  @override
  String get chooseLocalVideo => '选择本地视频';

  @override
  String get preparingLocalVideo => '正在准备本地视频';

  @override
  String get localVideoSource => '本地视频';

  @override
  String get videoSourceResolving => '正在解析视频源…';

  @override
  String get videoSourceReady => '资源解析成功，准备播放…';

  @override
  String get openingLocalVideo => '正在打开本地视频…';

  @override
  String get videoSourceResolutionTimedOut => '视频解析超时，请重试。';

  @override
  String get videoSourceResolutionFailed => '视频解析失败，请切换视频源重试。';

  @override
  String get localVideoNoTrack => '所选文件没有可播放的视频轨道，请选择视频文件。';

  @override
  String get localVideoValidationTimedOut => '视频校验超时。文件可能已损坏，或当前内核不支持该格式或编码。请重试或切换内核。';

  @override
  String get localVideoOpenFailed => '无法打开本地视频。文件可能无法读取、已损坏或不受当前内核支持。请选择其他文件或切换内核。';

  @override
  String get localVideoPlaybackFailed => '本地视频播放失败，请选择其他文件或切换内核。';

  @override
  String get onlineVideoPlaybackFailed => '视频播放失败，请切换视频源重试。';

  @override
  String get sourceActions => '数据源操作';

  @override
  String get openPlaybackPage => '浏览器播放页面';

  @override
  String get copySourceLink => '复制数据源链接';

  @override
  String get copied => '已复制';

  @override
  String get sourceLinkCopied => '数据源链接已复制';

  @override
  String lineLabel(Object line) {
    return '线路: $line';
  }

  @override
  String get recommendationsTitle => '相关推荐';

  @override
  String get recommendationAd => '广告';

  @override
  String get recommendationLoadFailed => '推荐数据获取失败';

  @override
  String get videoSettingsTitle => '视频设置';

  @override
  String get playbackInfoTitle => '播放信息';

  @override
  String get playbackInfoStatus => '状态';

  @override
  String get playbackInfoMediaTitle => '标题';

  @override
  String get playbackInfoEpisode => '集数';

  @override
  String get playbackInfoVideoUrl => '视频 URL';

  @override
  String get playbackInfoUserAgent => 'User-Agent';

  @override
  String get playbackInfoProgress => '进度';

  @override
  String get playbackInfoResolution => '分辨率';

  @override
  String get playbackInfoFrameRate => '帧率';

  @override
  String get playbackInfoVideoCodec => '视频编码';

  @override
  String get playbackInfoVideoBitrate => '视频码率';

  @override
  String get playbackInfoAudioCodec => '音频编码';

  @override
  String get playbackInfoAudioBitrate => '音频码率';

  @override
  String get playbackInfoAudioFormat => '音频格式';

  @override
  String get playbackInfoInputRate => '实时输入';

  @override
  String get playbackInfoIdle => '空闲';

  @override
  String get playbackInfoPlaying => '播放中';

  @override
  String get paused => '已暂停';

  @override
  String get playbackInfoCompleted => '已播完';

  @override
  String get playbackInfoSwitchingKernel => '正在切换内核';

  @override
  String get playbackInfoSoftwareDecoding => '软件解码';

  @override
  String get scheduledOff => '定时关闭';

  @override
  String minutesUnit(Object count) {
    return '$count分钟';
  }

  @override
  String hoursUnit(Object count) {
    return '$count小时';
  }

  @override
  String hoursMinutesUnit(Object hours, Object minutes) {
    return '$hours小时$minutes分钟';
  }

  @override
  String get confirm => '确定';

  @override
  String get moreSettingsBuilding => '更多设置正在施工中...';

  @override
  String get lockPlayerControls => '锁定播放控件';

  @override
  String get unlockPlayerControls => '解锁播放控件';

  @override
  String get exitFullscreen => '退出全屏';

  @override
  String skipSeconds(Object seconds) {
    return '跳过$seconds秒';
  }

  @override
  String get settings => '设置';

  @override
  String get turnOffDanmaku => '关闭弹幕';

  @override
  String get turnOnDanmaku => '开启弹幕';

  @override
  String get danmakuSettings => '弹幕设置';

  @override
  String get loginToSendDanmaku => '登录后才能发送弹幕';

  @override
  String get pause => '暂停';

  @override
  String get play => '播放';

  @override
  String get nextEpisode => '下一集';

  @override
  String get playbackRate => '倍速';

  @override
  String get sendDanmakuHint => '发送弹幕...';

  @override
  String waitToSendDanmaku(Object seconds) {
    return '请等待$seconds秒后再发…';
  }

  @override
  String get collectionPlanToWatch => '想看';

  @override
  String get collectionWatched => '看过';

  @override
  String get collectionWatching => '在看';

  @override
  String get collectionOnHold => '搁置';

  @override
  String get collectionAbandoned => '抛弃';

  @override
  String get cancelCollection => '取消收藏';

  @override
  String get searchCollection => '搜索收藏';

  @override
  String get filterCollection => '筛选收藏';

  @override
  String get collectionSortWatch => '最近';

  @override
  String get collectionKeywordHint => '输入收藏关键词';

  @override
  String get search => '搜索';

  @override
  String get imageSearch => '图片搜索';

  @override
  String get switchToUploadImage => '改为上传图片文件';

  @override
  String get switchToImageUrl => '改为输入图片 URL';

  @override
  String get searching => '搜索中...';

  @override
  String get startSearch => '开始搜索';

  @override
  String get tapToSelectImage => '点击选择图片';

  @override
  String get supportedImageFormats => '支持 JPG、PNG、WEBP 格式';

  @override
  String get imagePreviewFailed => '图片预览失败';

  @override
  String get imageSelected => '已选择图片';

  @override
  String get tapToReselectImage => '点击可重新选择图片';

  @override
  String get reselect => '重新选择';

  @override
  String get enterImageUrl => '请输入图片链接';

  @override
  String get clear => '清除';

  @override
  String get enterImageUrlToPreview => '输入图片链接后预览';

  @override
  String get imageLoadFailed => '图片加载失败';

  @override
  String get checkImageUrl => '请检查链接是否有效';

  @override
  String get recognizingImage => '正在识别图片';

  @override
  String get matchingAnimeFromImage => '请稍候，正在从截图中匹配番剧信息';

  @override
  String get imageSearchResultPlaceholder => '搜索结果将在这里展示';

  @override
  String get noImageSearchResults => '未获取到搜索结果';

  @override
  String get startImageSearchHint => '选择图片文件或输入图片链接后开始搜索';

  @override
  String get recognitionResults => '识别结果';

  @override
  String get originalAspectRatioTip => '仅支持使用原始比例番剧截图搜索结果';

  @override
  String get clearScreenshotTip => '截图应清晰，避免过度压缩或添加水印';

  @override
  String get searchEnginePoweredBy => '搜索引擎由 ';

  @override
  String get providesSupport => ' 提供支持';

  @override
  String get searchAnimeByImage => '以图搜番';

  @override
  String get searchSuggestions => '搜索建议';

  @override
  String searchResultCount(Object count) {
    return '搜索到 $count 条内容';
  }

  @override
  String get enterKeywordToSearch => '输入关键词开始搜索';

  @override
  String get searchHistory => '搜索历史';

  @override
  String get clearAll => '清除全部';

  @override
  String get delete => '删除';

  @override
  String get refreshFailedRetry => '刷新失败，请稍后重试';

  @override
  String get noData => '暂无数据';

  @override
  String get noMore => '没有更多了';

  @override
  String get loginToCollect => '登录后收藏';

  @override
  String get collectionLoadFailed => '加载失败，请稍后重试';

  @override
  String get collectionLoadMoreFailed => '加载更多失败，请稍后重试';

  @override
  String get moreMenu => '更多菜单';

  @override
  String get profileLoadFailed => '获取用户资料失败';

  @override
  String get profileExpired => '用户资料已失效';

  @override
  String get noUserProfile => '暂无用户资料';

  @override
  String get confirmLogout => '确认退出';

  @override
  String get logoutConfirmation => '确定要退出登录吗？';

  @override
  String get logout => '退出登录';

  @override
  String get playbackHistory => '播放记录';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get refreshCurrentTab => '刷新当前标签';

  @override
  String get showUserInfo => '显示用户信息';

  @override
  String get hideUserInfo => '隐藏用户信息';

  @override
  String joinedDate(Object date) {
    return '$date加入';
  }

  @override
  String get userInfoSettings => '用户信息';

  @override
  String get accountSettings => '账户设置';

  @override
  String get appAppearance => '应用与外观';

  @override
  String get themeStyle => '主题样式';

  @override
  String get playbackResources => '播放资源';

  @override
  String get sourceManagement => '数据源管理';

  @override
  String get playerSettings => '播放器设置';

  @override
  String get playerShortcuts => '播放器快捷键';

  @override
  String get playerShortcutsDescription => '在播放页面使用以下键盘快捷键控制播放器。';

  @override
  String get playerShortcutPlayPause => '播放 / 暂停';

  @override
  String get playerShortcutSeekBackward => '快退';

  @override
  String get playerShortcutSeekForward => '快进';

  @override
  String playerShortcutSeekSeconds(int seconds) {
    return '每次 $seconds 秒';
  }

  @override
  String get playerShortcutSpeedUp => '提高播放倍速';

  @override
  String get playerShortcutSpeedDown => '降低播放倍速';

  @override
  String get playerShortcutResetSpeed => '恢复 1× 播放';

  @override
  String get playerShortcutSpeedStep => '倍速调整幅度';

  @override
  String playerShortcutSpeedStepValue(String step) {
    return '每次 $step×';
  }

  @override
  String playerShortcutSeekSecondsRange(int min, int max) {
    return '请输入 $min～$max 秒的整数';
  }

  @override
  String get playerShortcutVolumeUp => '增加音量';

  @override
  String get playerShortcutVolumeDown => '减少音量';

  @override
  String get playerShortcutPressKey => '请按下按键';

  @override
  String get playerShortcutConflict => '该按键已被其他功能使用';

  @override
  String get playerShortcutEnterFullscreen => '进入全屏';

  @override
  String get playerShortcutScreenshot => '截图';

  @override
  String get playerShortcutToggleDanmaku => '开关弹幕';

  @override
  String get playerShortcutLongPressFastForward => '长按加速';

  @override
  String get playbackSettings => '播放设置';

  @override
  String get otherSettings => '其他';

  @override
  String get about => '关于';

  @override
  String get projectUpdates => '更新信息';

  @override
  String get projectWebsite => '项目官网';

  @override
  String get websiteWindowOpened => '官网已在独立窗口中打开';

  @override
  String get openWebsiteWindow => '打开官网窗口';

  @override
  String get projectUpdatesLoadFailed => '更新信息加载失败';

  @override
  String get errorLogs => '错误日志';

  @override
  String get errorLogsEmpty => '暂无日志';

  @override
  String get errorLogsLoadFailed => '加载日志失败';

  @override
  String get errorLogsClear => '清空日志';

  @override
  String get errorLogsClearConfirmation => '确定要清空日志吗？';

  @override
  String get errorLogsCopy => '复制日志';

  @override
  String get errorLogsCopied => '已复制到剪贴板';

  @override
  String get errorLogsCleared => '日志已清空';

  @override
  String get errorLogsClearFailed => '清空日志失败';

  @override
  String get errorLogsCopyFailed => '复制日志失败';

  @override
  String get errorLogsAnalyze => '分析日志文件';

  @override
  String get errorLogsOpen => '打开日志文件';

  @override
  String get errorLogsOpenFailed => '打开日志文件失败';

  @override
  String get errorLogsShareFailed => '分享日志文件失败';

  @override
  String get themeMode => '主题模式';

  @override
  String get darkMode => '深色模式';

  @override
  String get darkModeSubtitle => '深色护眼';

  @override
  String get lightMode => '浅色模式';

  @override
  String get lightModeSubtitle => '明亮清爽';

  @override
  String get followSystem => '跟随系统';

  @override
  String get autoAdapt => '自动适配';

  @override
  String get themeColor => '主题颜色';

  @override
  String get fontStyle => '字体样式';

  @override
  String get customAppFont => '自定义应用字体';

  @override
  String get customDanmakuFont => '自定义弹幕字体';

  @override
  String get followAppFont => '跟随应用字体';

  @override
  String get autoNextEpisode => '自动跳转下一集';

  @override
  String get autoNextEpisodeSubtitle => '播放完成后自动切换到下一集';

  @override
  String get adBlocker => '过滤广告';

  @override
  String get adBlockerSubtitle => '过滤视频中插入的广告切片';

  @override
  String get skipDuration => '跳过时长（秒）';

  @override
  String get skipDurationSubtitle => '用于跳过视频 OP/ED';

  @override
  String get seconds => '秒';

  @override
  String get playbackProgress => '播放进度';

  @override
  String get saveEpisodeProgress => '保存剧集进度';

  @override
  String get saveEpisodeProgressSubtitle => '播放至90%自动保存剧集进度，下次从未观看的剧集开始播放';

  @override
  String get showMiniProgressBar => '显示迷你进度条';

  @override
  String get showMiniProgressBarSubtitle => '播放器控件隐藏时，在底部显示迷你播放进度';

  @override
  String get playbackControl => '播放控制';

  @override
  String get longPressFastForwardSpeed => '长按快进速度';

  @override
  String get danmakuDisplayType => '弹幕显示类型';

  @override
  String get danmakuChineseConversion => '简繁转换';

  @override
  String get danmakuFaceAnalysis => '弹幕避让';

  @override
  String get danmakuFaceModelDownload => '下载模型';

  @override
  String get inUse => '使用中';

  @override
  String get danmakuFaceModelSelect => '使用此模型';

  @override
  String get danmakuModelApiUnknown => '暂无法确认模型的 API 版本';

  @override
  String get danmakuModelApiUnsupported => '此模型版本需要更新应用';

  @override
  String get danmakuFaceModelDeleteConfirmation => '删除这个已下载的模型？';

  @override
  String get off => '关闭';

  @override
  String get danmakuChineseToTraditional => '简体转繁体';

  @override
  String get danmakuChineseToSimplified => '繁体转简体';

  @override
  String get scrollingDanmaku => '滚动弹幕';

  @override
  String get topDanmaku => '顶部弹幕';

  @override
  String get bottomDanmaku => '底部弹幕';

  @override
  String get danmakuSourcePlatform => '弹幕来源平台';

  @override
  String get danmakuStyle => '弹幕样式';

  @override
  String get danmakuColor => '弹幕颜色';

  @override
  String get showBorder => '显示边框';

  @override
  String get fontStroke => '字体描边';

  @override
  String get showColor => '显示颜色';

  @override
  String get massiveMode => '密集模式';

  @override
  String get danmakuSpeedTitle => '弹幕速度';

  @override
  String danmakuSpeed(Object percent) {
    return '速度：$percent%';
  }

  @override
  String get opacity => '透明度';

  @override
  String get fontSize => '字体大小';

  @override
  String get fontWeight => '字体粗细';

  @override
  String get displayArea => '显示区域';

  @override
  String get logoutSuccess => '已退出登录';

  @override
  String get openAuthorizationFailed => '打开授权页面失败';

  @override
  String get loginStateLoadFailed => '加载登录状态失败';

  @override
  String get notLoggedIn => '尚未登录';

  @override
  String get loginToManageAccount => '登录后可管理账户信息、绑定 Bangumi 账号';

  @override
  String get login => '登录';

  @override
  String get error => '错误';

  @override
  String get moreActions => '更多操作';

  @override
  String get unableOpenLink => '无法打开链接';

  @override
  String get websiteLinkCopied => '网站链接已复制到剪贴板';

  @override
  String saveImageFailed(Object error) {
    return '保存图片失败: $error';
  }

  @override
  String get openInBrowser => '浏览器查看';

  @override
  String get downloadCover => '下载封面';

  @override
  String get copyWebsite => '复制网站';

  @override
  String get loginSuccess => '登录成功';

  @override
  String get welcomeTo => '欢迎来到 ';

  @override
  String get loginToManageCollection => '登录后进行收藏管理';

  @override
  String get email => '邮箱';

  @override
  String get password => '密码';

  @override
  String get enterEmail => '请输入邮箱';

  @override
  String get invalidEmail => '请输入有效邮箱';

  @override
  String get enterPassword => '请输入密码';

  @override
  String get passwordMinLength => '密码至少需要 6 位';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get forgotPassword => '忘记密码';

  @override
  String get loggingIn => '登录中...';

  @override
  String get bangumiAuthorizeLogin => 'Bangumi 授权登录';

  @override
  String get bangumi => 'Bangumi';

  @override
  String get noAccount => '还没有账号？';

  @override
  String get registerNow => '立即注册';

  @override
  String get authorizeLogin => '授权登录';

  @override
  String get registerAccount => '注册账号';

  @override
  String get registerSuccess => '注册成功';

  @override
  String get registerTitle => '注册';

  @override
  String get createAccount => '创建账号';

  @override
  String get registerSubtitle => '加入 AnimeFlow，同步你的追番体验';

  @override
  String get enterGraphicCaptcha => '请先填写图形验证码';

  @override
  String get emailCodeSent => '验证码已发送，请查收邮件';

  @override
  String get invalidEmailFormat => '邮箱格式不正确';

  @override
  String get confirmPassword => '确认密码';

  @override
  String get passwordLengthRange => '密码长度需在 6-30 位之间';

  @override
  String get enterConfirmPassword => '请再次输入密码';

  @override
  String get passwordMismatch => '两次输入的密码不一致';

  @override
  String get emailVerificationCode => '邮箱验证码';

  @override
  String get enterEmailCode => '请输入邮箱验证码';

  @override
  String get emailCodeLength => '验证码为 6 位数字';

  @override
  String get haveAccountBackToLogin => '已有账号？返回登录';

  @override
  String get accountInfo => '账户信息';

  @override
  String get thirdPartyAccounts => '第三方账号';

  @override
  String get accountActions => '账户操作';

  @override
  String get nicknameUpdated => '昵称已更新';

  @override
  String get waitingBangumiAuthorization => '正在等待 Bangumi 授权结果...';

  @override
  String get authorizing => '授权中...';

  @override
  String get bound => '已绑定';

  @override
  String get unbound => '未绑定';

  @override
  String get loading => '加载中...';

  @override
  String get bindStatusLoadFailed => '获取绑定状态失败';

  @override
  String get bindBangumiHint => '绑定 Bangumi 后可双向同步收藏数据';

  @override
  String get bindBangumiAccount => '绑定 Bangumi 账号';

  @override
  String get confirmUnbind => '确认解绑';

  @override
  String get unbindConfirmation => '确定要解绑 Bangumi 账号吗？解绑后可能影响部分功能。';

  @override
  String get confirmUnbindAction => '确定解绑';

  @override
  String get unbind => '解绑';

  @override
  String get bangumiBindSuccessHint => 'Bangumi 授权与绑定应可正常使用。';

  @override
  String get bangumiBindFailureHint => '授权或绑定 Bangumi 时，建议开启 VPN 或代理后重试。';

  @override
  String version(Object version) {
    return '版本 $version';
  }

  @override
  String get autoUpdate => '自动更新';

  @override
  String get openSource => '开源地址';

  @override
  String get unableOpenWeb => '无法打开网页';

  @override
  String get deviceUnsupportedWeb => '你的设备可能不支持此功能';

  @override
  String get thanks => '鸣谢';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get specialThanks => '特别鸣谢';

  @override
  String get thanksDescription => '感谢以下优秀的开源项目和技术支持，让 AnimeFlow 变得更好';

  @override
  String get kazumiWebViewSupport => 'Kazumi 项目提供的 WebView 技术支持';

  @override
  String get mediaKitDescription => '跨平台视频播放器，支持高质量视频播放';

  @override
  String get echHttpDescription => '提供 ECH 支持，改善图片加载体验';

  @override
  String get canvasDanmakuDescription => '弹幕插件，提供流畅的弹幕绘制';

  @override
  String get dandanplayDescription => '提供丰富的弹幕数据源';

  @override
  String get bangumiDescription => '提供番剧信息和用户数据同步服务';

  @override
  String get anime4kDescription => '超分辨率技术，提升视频画质';

  @override
  String get traceMoeDescription => '提供以图识别番功能';

  @override
  String get sponsor => '赞助';

  @override
  String get sponsorHeroTitle => '支持 AnimeFlow';

  @override
  String get sponsorHeroDescription =>
      'AnimeFlow 始终坚持免费、开源、无广告。你的每一份支持，都会用于服务器与带宽开销、持续开发与维护，让这个项目走得更远。';

  @override
  String get sponsorReasonsTitle => '你的支持用在哪里';

  @override
  String get sponsorReasonsDescription =>
      '服务器与带宽：番剧数据、插件与版本更新都依赖服务器和 CDN，赞助用于分担这些持续开销。\n持续开发与维护：修复问题、适配新平台，打磨播放器、弹幕和插件体验。\n保持纯粹：拒绝开屏广告、不售卖用户数据，赞助是让项目健康运转的最好方式。';

  @override
  String get sponsorMethodsTitle => '赞助方式';

  @override
  String get sponsorAfdian => '爱发电';

  @override
  String get sponsorAfdianDescription => '适合长期支持，可按月赞助，也能留下你的昵称。';

  @override
  String get sponsorAlipay => '支付宝';

  @override
  String get sponsorAlipayDescription => '扫码或转账，一次性支持，方便快捷。';

  @override
  String get sponsorWechat => '微信赞赏';

  @override
  String get sponsorWechatDescription => '扫码赞赏，金额随心。';

  @override
  String get sponsorGithub => 'GitHub Sponsors';

  @override
  String get sponsorGithubDescription => '面向开发者，支持按月赞助并展示在个人主页。';

  @override
  String get sponsorUnavailable => '该赞助渠道即将开放，敬请期待';

  @override
  String get sponsorFooterTitle => '感谢每一份支持';

  @override
  String get sponsorFooterDescription => '无论金额多少，都谢谢你愿意支持 AnimeFlow ❤️ 点个 Star、帮忙宣传或反馈问题，同样是最好的支持。';

  @override
  String fontRefreshFailed(Object error) {
    return '刷新失败：$error';
  }

  @override
  String get refreshFontList => '刷新字体列表';

  @override
  String get localFonts => '本地字体';

  @override
  String get importFont => '导入字体';

  @override
  String fontFormats(int limit) {
    return '支持 TTF、OTF 和 TTC 文件，单个文件最大 $limit MiB';
  }

  @override
  String fontTooLarge(int limit) {
    return '字体文件不能超过 $limit MiB';
  }

  @override
  String get fontImported => '字体已导入';

  @override
  String get invalidFontFile => '请选择有效的 TTF、OTF 或 TTC 字体文件';

  @override
  String get fontImportFailed => '导入失败，请检查文件是否可读及存储空间是否充足';

  @override
  String get fontLibrary => '字体库';

  @override
  String get currentFont => '当前字体';

  @override
  String get currentFontPreview => '当前效果';

  @override
  String get onlineFonts => '在线字体';

  @override
  String get noDownloadedFonts => '暂无已下载字体';

  @override
  String get applyFontAction => '应用';

  @override
  String get fontMirrorLabel => '字体下载线路';

  @override
  String get fontMirrorSubtitle => '用于字体列表、预览与下载';

  @override
  String get fontDelayHint => '新上架的字体可能会延迟显示';

  @override
  String get fontRestartHint => '如果字体效果没有完全显示请重启应用';

  @override
  String get noOtherFonts => '暂无其他可用字体';

  @override
  String get downloadedOrphanFonts => '本地已下载（远程已下架）';

  @override
  String get orphanFontDescription => '以下字体不再出现在远程仓库，但本地仍保留有字体文件。可在此处直接删除或继续应用。';

  @override
  String get fontListLoadFailed => '加载字体列表失败';

  @override
  String get systemFontSubtitle => '使用系统默认字体';

  @override
  String fontAuthorInfo(Object author, Object size) {
    return '$author · $size';
  }

  @override
  String get downloadFont => '下载字体';

  @override
  String get appliedFont => '已应用，点击取消使用';

  @override
  String get applyFont => '点击应用此字体';

  @override
  String get deleteDownloadedFont => '删除已下载字体';

  @override
  String get downloadFontFailedRetry => '下载失败，点击重试';

  @override
  String get deleteFont => '删除字体';

  @override
  String deleteSelectedFontConfirmation(Object fontName) {
    return '将删除「$fontName」的本地文件，并恢复为系统字体，确定继续？';
  }

  @override
  String deleteFontConfirmation(Object fontName) {
    return '确定删除「$fontName」的本地字体文件？';
  }

  @override
  String get previewLoadFailed => '预览加载失败';

  @override
  String get fontPreviewHeadline => '欢迎使用 AnimeFlow';

  @override
  String get orphanFontAvailable => '远程仓库已下架，仍可继续使用本地字体';

  @override
  String get orphanFontMissing => '本地字体文件已丢失，可在此处清理记录';

  @override
  String get confirmDelete => '确认删除';

  @override
  String deleteSourceConfirmation(Object name) {
    return '确定要删除数据源 \"$name\" 吗？此操作不可恢复。';
  }

  @override
  String get deleteSuccess => '删除成功';

  @override
  String get deleteFailed => '删除失败';

  @override
  String sourceDeleted(Object name) {
    return '数据源 \"$name\" 已被删除';
  }

  @override
  String sourceDeleteFailed(Object error, Object name) {
    return '删除数据源 \"$name\" 时发生错误：$error';
  }

  @override
  String get downloadConfig => '下载配置';

  @override
  String get addSource => '添加数据源';

  @override
  String get editSource => '编辑数据源';

  @override
  String get saveFailed => '保存失败';

  @override
  String dataSaveFailed(Object error) {
    return '数据保存失败：$error';
  }

  @override
  String get fieldRequired => '此字段不能为空';

  @override
  String get versionNumber => '版本号';

  @override
  String get versionExample => '如（1.0.0）';

  @override
  String get sourceName => '名称';

  @override
  String get sourceNameHint => '网站名称，唯一值避免与其他配置名称重复，否则将被覆盖';

  @override
  String get iconLink => '图标链接';

  @override
  String get websiteLink => '网站链接';

  @override
  String get websiteLinkHint => '网站主链接，避免以 / 结尾';

  @override
  String get searchLink => '搜索链接';

  @override
  String searchLinkHint(Object keyword) {
    return '用$keyword搜索关键字，示例：https://dm.xifanacg.com/search.html?wd=$keyword';
  }

  @override
  String get searchContentList => '搜索内容列表';

  @override
  String get searchListName => '搜索列表名称';

  @override
  String get searchListLink => '搜索列表链接';

  @override
  String get lineName => '线路名称';

  @override
  String get episodeList => '剧集列表';

  @override
  String get episode => '剧集';

  @override
  String get episodeHint => '剧集链接，从剧集列表中获取的数据的 XPath';

  @override
  String get antiCrawlerOptional => '反爬 / 验证码（可选）';

  @override
  String get enableWebViewCaptcha => '启用 WebView 验证码处理';

  @override
  String get webViewCaptchaSubtitle => '搜索触发验证码时，用 WebView 完成验证并保存 Cookie';

  @override
  String get captchaType => '验证类型';

  @override
  String get imageCaptchaManual => '图片验证码（手动输入）';

  @override
  String get autoClickCaptcha => '自动点击验证按钮';

  @override
  String get captchaImageXPath => '验证码图片 XPath';

  @override
  String get captchaImageXPathHint => 'WebView 内定位验证码图片元素';

  @override
  String get captchaInputXPath => '验证码输入框 XPath';

  @override
  String get captchaInputXPathHint => '供用户输入验证码的 input 元素';

  @override
  String get submitCaptchaXPath => '提交验证码按钮 XPath';

  @override
  String get verifyButtonXPath => '验证按钮 XPath';

  @override
  String get submitCaptchaHint => '点击后提交验证码的按钮';

  @override
  String get autoClickCaptchaHint => '检测到后自动点击的验证按钮（如「我不是机器人」）';

  @override
  String get downloadSuccess => '下载成功';

  @override
  String pluginDownloaded(Object name) {
    return '插件 \"$name\" 已下载';
  }

  @override
  String pluginDownloadFailed(Object name, Object error) {
    return '下载插件 \"$name\" 时发生错误：$error';
  }

  @override
  String get updateSuccess => '更新成功';

  @override
  String pluginUpdated(Object name, Object version) {
    return '插件 \"$name\" 已更新到版本 $version';
  }

  @override
  String pluginUpdateFailed(Object name, Object error) {
    return '更新插件 \"$name\" 时发生错误：$error';
  }

  @override
  String get sharePlugin => '分享插件';

  @override
  String get importPlugin => '导入插件';

  @override
  String pluginShareFailed(Object name, Object error) {
    return '分享插件 \"$name\" 失败：$error';
  }

  @override
  String pluginImported(Object name) {
    return '插件 \"$name\" 已导入';
  }

  @override
  String pluginImportFailed(Object error) {
    return '导入插件失败：$error';
  }

  @override
  String get copyPlugin => '复制插件';

  @override
  String get importPluginFile => '从 JSON 文件导入插件';

  @override
  String get pastePlugin => '从剪切板导入插件';

  @override
  String pluginCopied(Object name) {
    return '插件 \"$name\" 已复制到剪切板';
  }

  @override
  String pluginCopyFailed(Object name, Object error) {
    return '复制插件 \"$name\" 失败：$error';
  }

  @override
  String get downloadSources => '下载数据源';

  @override
  String get downloadSourcesSubtitle => '当前会从 GitHub 仓库中下载数据源，注意网络环境，下拉刷新数据';

  @override
  String get useMirror => '使用镜像';

  @override
  String get useMirrorSubtitle => '无法直连 GitHub 时开启，通过镜像拉取插件列表';

  @override
  String get noDataRefresh => '没有找到数据，请刷新';

  @override
  String get downloaded => '已下载';

  @override
  String get updating => '更新中…';

  @override
  String get update => '更新';

  @override
  String pluginVersionDate(Object version, Object date) {
    return '版本：$version - $date';
  }

  @override
  String get collectionSyncTitle => '收藏同步';

  @override
  String get collectionSyncDescription => '绑定后，AnimeFlow 与 Bangumi 的收藏会双向同步';

  @override
  String get collectionSyncHint => '你发现 Bangumi 和 AnimeFlow 收藏不同步时，可以点击“同步 Bangumi 收藏”进行双向同步';

  @override
  String get collectionSyncStarted => '收藏同步已开始';

  @override
  String get syncStartFailed => '启动同步失败';

  @override
  String get refreshStatus => '刷新状态';

  @override
  String get refreshStatusFailed => '刷新状态失败';

  @override
  String syncedItems(Object count) {
    return '已同步 $count 条';
  }

  @override
  String get syncInProgress => '同步进行中…';

  @override
  String get manualSync => '手动同步';

  @override
  String get syncBangumiCollection => '同步收藏';

  @override
  String get syncStatusLoadFailed => '获取同步状态失败';

  @override
  String get syncStatusIdle => '未同步';

  @override
  String get syncStatusRunning => '同步中';

  @override
  String get syncStatusSuccess => '同步完成';

  @override
  String get syncStatusFailed => '同步失败';

  @override
  String get introduction => '简介';

  @override
  String get collection => '收藏';

  @override
  String get timeline => '时间线';

  @override
  String get userInfoUnavailable => '无法查询到用户信息';

  @override
  String get timelineComingSoon => '时间线功能待实现';

  @override
  String get statistics => '统计';

  @override
  String get bio => '个人简介';

  @override
  String get location => '所在地';

  @override
  String get website => '网站';

  @override
  String get mysteriousUser => '该用户很神秘';

  @override
  String get manualSearchResource => '手动搜索资源';

  @override
  String get searchByAlias => '使用别名搜索';

  @override
  String get restoreDefaultSearchKeyword => '恢复默认关键词';

  @override
  String fetchingResource(Object website) {
    return '正在获取 $website 的资源';
  }

  @override
  String get reSearchingResource => '当前站点正在重新检索，请稍候片刻。';

  @override
  String resourceRequestFailed(Object website) {
    return '$website 请求失败';
  }

  @override
  String resourceNotFoundForSite(Object website) {
    return '$website 暂未搜到资源';
  }

  @override
  String get noPlayableSourceHint => '没有检索到可用播放源。你可以稍后重试，或切换其他站点。';

  @override
  String get searchAgain => '重新搜索';

  @override
  String get unnamedLine => '未命名线路';

  @override
  String get descending => '倒序';

  @override
  String get ascending => '升序';

  @override
  String get lineFilter => '线路筛选';

  @override
  String get allLines => '全部线路';

  @override
  String currentEpisodeCount(Object count) {
    return '当前集($count)';
  }

  @override
  String allEpisodesCount(Object count) {
    return '全集($count)';
  }

  @override
  String get noPlayableSourceForEpisode => '当前剧集暂无可用播放源';

  @override
  String get episodeNotInResultsHint => '当前选中剧集不在这些结果里。你可以切到“全部集数”手动指定资源站集数。';

  @override
  String get episodeNoSourceHint => '当前剧集没有匹配到对应播放源。';

  @override
  String get noSelectableEpisodes => '暂无可选集数';

  @override
  String get siteNoEpisodes => '当前站点没有返回可用播放集数。';

  @override
  String videoSourceLoadFailed(Object error) {
    return '获取视频源失败: $error';
  }

  @override
  String get matchLabel => '匹配度:';

  @override
  String get verificationSuccess => '验证成功';

  @override
  String get verificationRetrying => '正在重新检索，请稍候…';

  @override
  String get enterCaptcha => '请输入验证码';

  @override
  String get captchaMayBeWrong => '验证码可能有误，请重新输入';

  @override
  String siteRequiresCaptcha(Object website) {
    return '$website 需要验证码验证';
  }

  @override
  String get verify => '进行验证';

  @override
  String siteAutoVerifying(Object website) {
    return '$website 正在自动完成验证，请稍候';
  }

  @override
  String captchaVerification(Object website) {
    return '$website 验证码验证';
  }

  @override
  String get loadingCaptchaImage => '正在加载验证码图片...';

  @override
  String get imageDecodeFailed => '图片解码失败';

  @override
  String episodeNumber(Object episode) {
    return '第$episode集';
  }

  @override
  String watchedLabel(Object progress) {
    return '观看$progress';
  }

  @override
  String playEpisode(Object episode) {
    return '$episode';
  }

  @override
  String get downloadsTitle => '下载管理';

  @override
  String get downloadTasksEmpty => '暂无下载任务';

  @override
  String get downloadSelectionTitle => '下载选集';

  @override
  String get downloadResources => '下载资源';

  @override
  String get downloadSettings => '下载设置';

  @override
  String get downloadLocation => '资源下载位置';

  @override
  String get downloadLocationUnavailable => '无法获取下载位置';

  @override
  String get downloadLocationSelect => '选择下载位置';

  @override
  String get downloadLocationUnsupported => '当前设备不支持自定义下载位置';

  @override
  String get downloadLocationPermissionDenied => '请授予存储访问权限后再修改下载位置';

  @override
  String get downloadLocationNotWritable => '无法写入所选目录，请选择其他下载位置';

  @override
  String get downloadLocationSelectFailed => '修改下载位置失败，请重试';

  @override
  String get downloadDirectoryAccessLost => '下载目录访问权限已失效，请在下载设置中重新选择目录并授予权限';

  @override
  String get downloadDirectoryWriteFailed => '下载目录不可用或无法写入，请检查存储设备、剩余空间和写入权限，或在下载设置中重新选择目录';

  @override
  String get downloadDanmaku => '同时下载弹幕';

  @override
  String get downloadDanmakuDescription => '下载完成后保存本地弹幕，失败不影响视频';

  @override
  String get downloadParallelEpisodes => '同时下载剧集数';

  @override
  String get downloadParallelEpisodesDescription => '同时下载的剧集数量';

  @override
  String get downloadParallelSegments => '分片并发数';

  @override
  String get downloadParallelSegmentsDescription => '单集同时下载的视频分片数量';

  @override
  String get downloadWithDanmaku => '含弹幕';

  @override
  String get downloadWithoutDanmaku => '无弹幕';

  @override
  String get expandDownloadEpisodes => '展开剧集';

  @override
  String get collapseDownloadEpisodes => '收起剧集';

  @override
  String selectedEpisodesCount(Object count) {
    return '已选 $count 集';
  }

  @override
  String get startDownload => '开始下载';

  @override
  String get resumeDownload => '继续下载';

  @override
  String get deleteDownloadTask => '删除下载任务';

  @override
  String deleteDownloadTaskConfirmation(Object episode) {
    return '确定删除「$episode」的下载资源吗？';
  }

  @override
  String downloadTaskProgress(Object completed, Object total) {
    return '已完成 $completed/$total';
  }

  @override
  String get queued => '排队中';

  @override
  String get downloadResolving => '解析中';

  @override
  String get downloadDownloadingStatus => '下载中';

  @override
  String get downloadCompletedStatus => '已完成';

  @override
  String get downloadFailedStatus => '已失败';

  @override
  String get resetPassword => '重置密码';

  @override
  String get newPassword => '新密码';

  @override
  String get backToLogin => '返回登录';

  @override
  String get resetPasswordDescription => '通过邮箱验证码重置登录密码，每个邮箱每天仅可重置一次';

  @override
  String get passwordResetSuccess => '密码重置成功，请使用新密码登录';

  @override
  String get enterNewPassword => '请输入新密码';

  @override
  String get confirmNewPassword => '确认新密码';

  @override
  String get enterConfirmNewPassword => '请再次输入新密码';

  @override
  String get sendEmailCode => '发送验证码';

  @override
  String get enterGraphicCaptchaCode => '输入6位验证码';

  @override
  String get downloadNotificationTitle => 'AnimeFlow 下载';

  @override
  String downloadNotificationStatus(Object active, Object completed, Object total, Object speed) {
    return '正在下载 $active 个任务 · 已完成 $completed/$total · $speed';
  }

  @override
  String get downloadPauseAll => '暂停全部';

  @override
  String downloadSizeProgress(Object downloaded, Object total) {
    return '$downloaded / $total';
  }

  @override
  String get playerKernel => '播放器内核';

  @override
  String get selectPlayerKernel => '选择播放器内核';

  @override
  String get playerKernelTroubleshootingHint => '播放页无法播放或发生闪退时，可尝试切换播放器内核';

  @override
  String get playerKernelSwitchFailed => '播放器内核切换失败';

  @override
  String get playerKernelMpv => 'Mpv';

  @override
  String get playerKernelMdk => 'MDK';

  @override
  String get hardwareDecoding => '硬件解码';

  @override
  String get hardwareDecodingHint => '优先使用硬件解码；切换后会重新加载当前视频。';

  @override
  String get hardwareDecodingFailed => '切换解码模式失败';

  @override
  String get danmakuWaitingForVideo => '等待视频加载完毕...';

  @override
  String get danmakuLoading => '弹幕加载中…';

  @override
  String get danmakuSwitching => '正在切换弹幕…';

  @override
  String get collectionSaved => '收藏已保存';

  @override
  String get collectionSavedLocally => '收藏已保存，暂未同步到 Bangumi';

  @override
  String get collectionSavedPending => '收藏已保存，等待同步到 Bangumi，服务端将自动重试';

  @override
  String get collectionSavedAuthRequired => '收藏已保存，但尚未同步到 Bangumi；请重新授权后再试';

  @override
  String get collectionSavedConflict => '收藏已保存，但与 Bangumi 数据存在冲突，自动同步已暂停';

  @override
  String get collectionSavedSynced => '收藏已保存并同步到 Bangumi';

  @override
  String get collectionSelectType => '请选择收藏分类';

  @override
  String get syncConflictsTitle => '处理收藏分类冲突';

  @override
  String syncPendingSummary(int conflicts, int failed) {
    return '收藏同步：$conflicts 条冲突，$failed 条失败';
  }

  @override
  String syncConflictSides(String local, String remote) {
    return 'AnimeFlow：$local · Bangumi：$remote';
  }

  @override
  String get syncUseLocal => '已加载条目采用 AnimeFlow';

  @override
  String get syncUseRemote => '已加载条目采用 Bangumi';

  @override
  String syncSubmitSelected(int count) {
    return '提交已选 $count 项';
  }

  @override
  String get syncLoadMore => '加载更多冲突';

  @override
  String get syncNoConflicts => '当前没有待选择的冲突';

  @override
  String get syncAccepted => '选择已接收，后台正在处理。可关闭此窗口，稍后查看结果。';

  @override
  String get syncResolveFailed => '部分选择可能已接收。请刷新核对；变化的条目需重新选择。';

  @override
  String get syncRefreshRequired => '刷新后继续处理';

  @override
  String get syncWaitingConflict => '等待处理冲突';

  @override
  String get syncPartialFailed => '部分失败';

  @override
  String get syncCancelled => '已取消';

  @override
  String get syncUnknown => '未知状态，请刷新';

  @override
  String get syncRetryMessage => '同步暂时失败，服务端会自动重试。恢复后继续检查冲突。';

  @override
  String get syncBindingChanged => '账号或 Bangumi 绑定已变更，请关闭后重新打开。';

  @override
  String get syncOpenConflicts => '处理冲突';

  @override
  String syncSubject(int id) {
    return '条目 $id';
  }

  @override
  String get sectionBasic => '基础信息';

  @override
  String get sectionSearch => '搜索配置';

  @override
  String get sectionChapter => '章节配置';

  @override
  String get searchModeLabel => '搜索模式';

  @override
  String get chapterModeLabel => '章节模式';

  @override
  String get requestMethod => '请求方法';

  @override
  String get requestUrl => '请求地址';

  @override
  String get requestHeaders => '请求头（JSON）';

  @override
  String get requestQuery => '查询参数（JSON）';

  @override
  String get requestBodyType => '请求体类型';

  @override
  String get requestBody => '请求体（JSON）';

  @override
  String get bodyTypeNone => '无';

  @override
  String get bodyTypeJson => 'JSON';

  @override
  String get bodyTypeForm => '表单';

  @override
  String get apiListPath => '搜索结果列表 JSONPath';

  @override
  String get apiNamePath => '名称 JSONPath';

  @override
  String get apiSourcePath => '链接 JSONPath';

  @override
  String get chapterFormat => '响应格式';

  @override
  String get chapterFormatNested => '嵌套结构';

  @override
  String get chapterFormatDelimited => '分隔符字符串';

  @override
  String get apiRoadsPath => '线路列表 JSONPath';

  @override
  String get apiRoadNamePath => '线路名称 JSONPath';

  @override
  String get apiEpisodesPath => '剧集列表 JSONPath';

  @override
  String get apiEpisodeNamePath => '剧集名称 JSONPath';

  @override
  String get apiEpisodeUrlPath => '剧集地址 JSONPath';

  @override
  String get apiRoadNamesPath => '线路名称字段 JSONPath';

  @override
  String get apiRoadEpisodesPath => '剧集内容字段 JSONPath';

  @override
  String get apiRoadSeparator => '线路分隔符';

  @override
  String get apiEpisodeSeparator => '剧集分隔符';

  @override
  String get apiFieldSeparator => '字段分隔符';

  @override
  String get sectionPlayback => '播放配置';

  @override
  String get playbackModeLabel => '播放模式';

  @override
  String get playbackUrlPath => '播放地址 JSONPath';

  @override
  String get playbackRoadVariables => '线路变量（JSON）';

  @override
  String get playbackEpisodeVariables => '剧集变量（JSON）';

  @override
  String get apiVariables => '变量（JSON）';

  @override
  String get apiEpisodePage => '启用播放页模板';

  @override
  String get apiEpisodePageUrl => '播放页地址模板';

  @override
  String get apiEpisodePageQuery => '播放页查询参数（JSON）';

  @override
  String get captchaDetectType => '验证页检测方式';

  @override
  String get captchaDetectValue => '验证页检测内容';

  @override
  String get captchaPageUrl => '验证页地址';

  @override
  String get captchaDetectText => '文本';

  @override
  String get captchaDetectRegex => '正则';

  @override
  String get invalidJsonFormat => 'JSON 格式不正确';

  @override
  String pluginRequiresNewerClient(Object name) {
    return '插件 \"$name\" 需要更新 AnimeFlow 后才能使用';
  }

  @override
  String get pluginNeedsNewerClient => '需要更新客户端';

  @override
  String get voiceActorsTitle => '声优';

  @override
  String get noVoiceActors => '暂无声优信息';

  @override
  String voiceActorCareers(String careers) {
    return '职业：$careers';
  }

  @override
  String get voiceActorCareerSeiyu => '声优';

  @override
  String get voiceActorCareerActor => '演员';

  @override
  String get voiceActorCareerArtist => '艺人';

  @override
  String get clearImageCache => '清除图片缓存';

  @override
  String get clearImageCacheTitle => '清除图片缓存？';

  @override
  String get clearImageCacheDescription => '图片会在下次加载时重新下载。视频、记录和设置不会删除。';

  @override
  String get imageCacheCalculating => '正在统计…';

  @override
  String get imageCacheClearing => '正在清除…';

  @override
  String get imageCacheSizeFailed => '统计失败，请重试';

  @override
  String get imageCacheCleared => '图片缓存已清除';

  @override
  String get imageCacheClearFailed => '清除失败，请稍后重试';

  @override
  String get popularAnimeUpdateAvailable => '热门动画有更新，点击刷新';

  @override
  String get cacheUsageTitle => '缓存总大小';

  @override
  String get imageCacheLabel => '图片';

  @override
  String get animeInfoCacheLabel => '条目详情';

  @override
  String get userDataCacheLabel => '用户数据';

  @override
  String get cacheSelectAll => '全选';

  @override
  String get cacheDeselectAll => '取消全选';

  @override
  String get cacheSelectedSize => '已选缓存';

  @override
  String get clearSelectedCache => '清理所选';

  @override
  String get clearSelectedCacheTitle => '清理所选缓存？';

  @override
  String get clearSelectedCacheDescription => '缓存会在下次使用时重新加载。下载的视频、观看记录和设置会保留。';

  @override
  String get selectedCacheCleared => '所选缓存已清理';

  @override
  String get selectedCacheClearFailed => '部分缓存清理失败，请重试';

  @override
  String get rulesMirrorLabel => '规则下载线路';

  @override
  String get rulesMirrorSubtitle => '用于规则列表、下载与更新';

  @override
  String get updateDownloadRoute => '下载线路';

  @override
  String get updateDownloadRouteHint => '您可以在下方选择下载线路';

  @override
  String get updatesHeroTitle => '每一次更新，\n都让体验更进一步。';

  @override
  String get updatesHeroSubtitle => '查看 AnimeFlow 的版本记录与改进';

  @override
  String get latest => '最新';

  @override
  String get updatesHistory => '历史版本';

  @override
  String get updatesScrollHint => '向下滚动查看更多';

  @override
  String get updatesErrorTitle => '暂时无法获取更新';

  @override
  String get updatesErrorHint => '请检查网络连接，然后重试';

  @override
  String get updatesEmptyTitle => '还没有更新记录';

  @override
  String get updatesEmptyHint => '有新版本时，更新信息会显示在这里';

  @override
  String get updatesNoNotes => '暂无更新说明';

  @override
  String get updatesViewGithub => '查看 GitHub 版本';

  @override
  String get introWelcome => '今天，追哪部？';

  @override
  String get introAbout => '在 AnimeFlow 看每周新番，收藏想看的作品。下次打开，从上次停下的地方接着看。';

  @override
  String get introStationWelcome => '欢迎';

  @override
  String get introStationSources => '播放源';

  @override
  String get introStationAccount => '账号';

  @override
  String get introWatchlist => '收藏清单';

  @override
  String get introResume => '接着看';

  @override
  String get introScheduleHint => '按播出日期，看看今天有哪些新番更新。';

  @override
  String get introWatchlistHint => '遇到想看的作品，先收进清单。';

  @override
  String get introResumeHint => '再次打开剧集，从上次停下的地方继续。';

  @override
  String get introStart => '开始使用';

  @override
  String get introRules => '选几个常看的站点';

  @override
  String get introRulesBody => '下载对应规则后，就能从这些站点查找剧集。也可以稍后在设置里添加。';

  @override
  String get introNoRules => '还没下载规则';

  @override
  String get introNoRulesBody => '至少需要一条规则才能查找可播放的剧集。你也可以稍后在设置里添加规则。';

  @override
  String get introRulesLater => '稍后下载';

  @override
  String get introChooseRules => '返回选择';

  @override
  String get introNext => '下一步';

  @override
  String get introAccount => '带上你的追番清单';

  @override
  String get introAccountBody => '登录后可以在不同设备上同步收藏。想先看看？游客也能直接看番。';

  @override
  String get introGuest => '以游客身份进入';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get introExit => '退出';

  @override
  String get upscaleTitle => '超分辨率';

  @override
  String get upscaleLightweight => '轻量档';

  @override
  String get upscaleEfficiency => '效率档';

  @override
  String get upscaleQuality => '质量档';

  @override
  String get upscaleLowPower => '低功耗';

  @override
  String get pressBackAgainToExit => '再按一次返回键退出应用';

  @override
  String get defaultCollectionCategory => '默认收藏分类';

  @override
  String get defaultCollectionCategoryDescription => '选择打开我的收藏时展示的分类。';

  @override
  String get pageSettings => '页面设置';

  @override
  String get startupPage => '启动默认页面';

  @override
  String get startupPageDescription => '选择应用启动时默认展示的页面，下次启动时生效。';

  @override
  String get wallpaperImageSize => '图片尺寸';

  @override
  String get wallpaperBackdrop => '横向剧照';

  @override
  String get wallpaperPoster => '竖向海报';

  @override
  String wallpaperImageCount(int count) {
    return '共 $count 张图片';
  }

  @override
  String get favoriteWallpapers => '收藏壁纸';

  @override
  String get favoriteWallpapersSubtitle => '把喜欢的画面，留在这里。';

  @override
  String favoriteWallpapersCount(int count) {
    return '$count 个番剧';
  }

  @override
  String get favoriteWallpapersEmpty => '还没有收藏的壁纸';

  @override
  String favoriteWallpapersRemoveConfirm(String name) {
    return '确定取消收藏「$name」吗？';
  }

  @override
  String get favoriteWallpapersEmptyHint => '在壁纸详情中收藏喜欢的画面';

  @override
  String get favoriteWallpapersExplore => '去发现';

  @override
  String get favoriteWallpapersLoadMore => '加载更多';

  @override
  String get wallpaperDownload => '下载壁纸';

  @override
  String get wallpaperShare => '分享';

  @override
  String get wallpaperCopyLink => '复制链接';

  @override
  String get wallpaperMore => '更多壁纸';

  @override
  String get wallpaperViewAnime => '查看番剧';

  @override
  String get wallpaperPrevious => '上一张';

  @override
  String get wallpaperNext => '下一张';

  @override
  String wallpaperThumbnail(int index) {
    return '第 $index 张图片';
  }

  @override
  String get wallpaperActionFailed => '操作失败，请重试';

  @override
  String get wallpapers => '壁纸';

  @override
  String get changePassword => '修改密码';

  @override
  String get oldPassword => '旧密码';

  @override
  String get enterOldPassword => '请输入旧密码';

  @override
  String get changePasswordDescription => '修改成功后，所有设备的登录会话都会失效，请使用新密码重新登录。';

  @override
  String get passwordChangeSuccess => '密码修改成功，请使用新密码重新登录';

  @override
  String get passwordChangeFailed => '修改密码失败，请重试';

  @override
  String get generalSettingsTitle => '通用设置';

  @override
  String get languageLabel => '语言';

  @override
  String get echImageLoading => 'ECH 图片加载优化';

  @override
  String get echImageLoadingDescription => '通过 ECH 访问已配置域名的图片';

  @override
  String get echImageRoute => 'ECH 图片连接';

  @override
  String get echImageRouteHint => '添加需要通过 ECH 访问的图片域名。每个域名可分别配置固定 IP，留空时使用 DNS 解析。域名需发布可用的 ECH 配置。';

  @override
  String get echImageAddHost => '添加域名';

  @override
  String get echImageDuplicateHost => '域名不能重复';

  @override
  String get echImageHost => '图片域名';

  @override
  String get echImageFixedIp => '固定 IP';

  @override
  String get echImageAddIp => '添加 IP';

  @override
  String get echImageSave => '保存';

  @override
  String get echImageRestoreDefaults => '恢复默认值';

  @override
  String get echImageRestartRequired => '更改将在重启应用后生效。';

  @override
  String get echImageAutomaticIp => '自动解析 IP';

  @override
  String get echImageInvalidHost => '请输入有效域名，不含协议或路径';

  @override
  String get echImageIpRequired => 'IP 不能为空';

  @override
  String get echImageInvalidIp => '请输入有效的 IPv4 或 IPv6 地址';

  @override
  String get selectLanguageTooltip => '选择语言';

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get traditionalChineseTaiwan => '繁體中文（台灣）';

  @override
  String get traditionalChineseHongKong => '繁體中文（香港）';

  @override
  String get englishLanguage => 'English';

  @override
  String get recommend => '推荐';

  @override
  String get mine => '我的';

  @override
  String get anime => '动漫';

  @override
  String get community => '社区';

  @override
  String get searchAnimeHint => '搜索动漫番剧...';

  @override
  String get viewMore => '查看更多';

  @override
  String watchedProgress(Object episode, Object progress) {
    return '看到$episode话 $progress';
  }

  @override
  String get popularAnimeTitle => '热门动画';

  @override
  String get fitAuto => '自动填充';

  @override
  String get fitCrop => '裁剪填充';

  @override
  String get fitStretch => '拉伸填充';

  @override
  String get buffering => '正在缓冲...';

  @override
  String get loadFailed => '加载失败';

  @override
  String get updateAvailable => '有版本更新';

  @override
  String get disableAutoUpdate => '取消自动更新';

  @override
  String get updateLater => '稍后更新';

  @override
  String get cancelDownload => '取消下载';

  @override
  String get updateNow => '立即更新';

  @override
  String get updateDownloadHint => '安装包会在 GitHub 仓库中下载，国内网络速度较慢，请使用代理改善网络';

  @override
  String get downloading => '正在下载...';

  @override
  String get selectDownloadSource => '请选择下载地址:';

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get checkingForUpdates => '正在检查更新…';

  @override
  String get latestVersion => '当前为最新版本';

  @override
  String get downloadFailed => '下载失败';

  @override
  String updateDownloadFailed(Object error) {
    return '更新下载失败: $error';
  }

  @override
  String get downloadCancelled => '下载已取消';

  @override
  String get downloadCancelledMessage => '已取消下载';

  @override
  String get downloadComplete => '下载完成';

  @override
  String get packageDownloaded => '安装包已下载完成';

  @override
  String get openFailed => '打开失败';

  @override
  String openFileManagerFailed(Object error) {
    return '无法打开文件管理器: $error';
  }

  @override
  String get openPackageFolder => '打开安装包文件夹';

  @override
  String get openSourceLicense => '开源协议';

  @override
  String get noLicenseInfo => '暂无许可证信息';

  @override
  String get reload => '重新加载';

  @override
  String get todayBroadcast => '今日放送';

  @override
  String get animeScheduleTitle => '新番时间表';

  @override
  String get back => '返回';

  @override
  String get monday => '周一';

  @override
  String get tuesday => '周二';

  @override
  String get wednesday => '周三';

  @override
  String get thursday => '周四';

  @override
  String get friday => '周五';

  @override
  String get saturday => '周六';

  @override
  String get sunday => '周日';

  @override
  String releaseCount(Object count) {
    return '$count部';
  }

  @override
  String noUpdatesOnWeekday(Object weekday) {
    return '$weekday无番剧更新';
  }

  @override
  String get animeCount => '番剧数量';

  @override
  String get totalWatchers => '总观看人数';

  @override
  String get communityOnlineTitle => '社区在线';

  @override
  String get communityOnlineSubtitle => '因为热爱而相聚 · 与更多同好一起看番';

  @override
  String get communityOnlineVersionNotice => '社区在线仅展示 2.6.0+版本 的在线用户';

  @override
  String get communityConnectionConnected => '已连接 · 实时更新';

  @override
  String get communityConnectionConnecting => '连接中';

  @override
  String get communityConnectionReconnecting => '重连中';

  @override
  String get communityConnectionError => '连接失败';

  @override
  String get communityConnectionDisconnected => '未连接';

  @override
  String get communityConnectionRetry => '重试连接';

  @override
  String get watchingAnimeTitle => '正在观看的番剧';

  @override
  String watchingAnimeSummary(Object count, Object viewers) {
    return '共 $count 部 · $viewers 人正在观看';
  }

  @override
  String communityOnlineSummary(Object total, Object anonymous, Object loggedIn) {
    return '总在线 $total 人 · 匿名 $anonymous · 登录 $loggedIn';
  }

  @override
  String get totalOnlineUsers => '总人数';

  @override
  String get anonymousUsers => '匿名';

  @override
  String get loggedInUsers => '登录';

  @override
  String watchingPeople(Object count) {
    return '$count 人在看';
  }

  @override
  String get noUsersWatchingAnime => '当前还没有用户在观看番剧';

  @override
  String get averageRating => '平均评分';

  @override
  String calendarSummary(Object weekday, Object releases, Object viewers) {
    return '周$weekday上映$releases部,总$viewers人收看';
  }

  @override
  String get noUpdatesToday => '今日无番剧更新';

  @override
  String get forumUnderConstruction => '施工中...';

  @override
  String get rankingTitle => '排行榜';

  @override
  String get allYears => '全部年份';

  @override
  String get allMonths => '全部月份';

  @override
  String get all => '全部';

  @override
  String yearSuffix(Object year) {
    return '$year年';
  }

  @override
  String monthSuffix(Object month) {
    return '$month月';
  }

  @override
  String get sortRank => '排名';

  @override
  String get sortTrends => '热门';

  @override
  String get sortDate => '日期';

  @override
  String get filter => '筛选';

  @override
  String get resetFilters => '重置';

  @override
  String get filterWallpapers => '筛选壁纸';

  @override
  String get sortLabel => '排序方式';

  @override
  String get wallpaperKeywordHint => '输入番剧关键词';

  @override
  String get rankingEnd => '到底了';

  @override
  String rankingLoadFailed(Object error) {
    return '加载失败: $error';
  }

  @override
  String get retry => '重试';

  @override
  String get tagsTitle => '标签';

  @override
  String get detailsTitle => '详情';

  @override
  String get charactersTitle => '角色';

  @override
  String get charactersLoadFailed => '加载角色信息失败';

  @override
  String get noCharacters => '暂无角色信息';

  @override
  String get characterWorks => '出演';

  @override
  String get backToTop => '返回顶部';

  @override
  String get noComments => '暂无吐槽';

  @override
  String get characterWorksLoadFailed => '加载出演作品失败';

  @override
  String get noCharacterWorks => '暂无出演作品';

  @override
  String get viewDetails => '查看详情';

  @override
  String get producersTitle => '制作人';

  @override
  String get relatedTitle => '关联条目';

  @override
  String get commentsTitle => '吐槽';

  @override
  String episodeCount(Object count) {
    return '全$count话';
  }

  @override
  String get confirmAllWatched => '确认全部已看';

  @override
  String get confirmAllWatchedMessage => '确定将该番剧的全部剧集标记为已看吗？';

  @override
  String get markAllWatchedSuccess => '已将全部剧集标记为已看';

  @override
  String loadedEpisodes(Object count) {
    return '已加载 $count 集';
  }

  @override
  String get allWatched => '全部已看';

  @override
  String yourRating(Object rating) {
    return '你的评分:$rating';
  }

  @override
  String ratingCount(Object count) {
    return '($count)人评分';
  }

  @override
  String collectionCount(Object count) {
    return '$count收藏/';
  }

  @override
  String watchingCount(Object count) {
    return '$count在看/';
  }

  @override
  String droppedCount(Object count) {
    return '$count抛弃';
  }

  @override
  String get pleaseLogin => '请先登录';

  @override
  String get loginBeforeDanmaku => '请先登录后再发送弹幕';

  @override
  String get tip => '提示';

  @override
  String get danmakuSent => '弹幕发送成功';

  @override
  String get danmakuUnsupported => '当前状态不支持发送弹幕';

  @override
  String get episodeSelection => '选集';

  @override
  String get subjectStillsTitle => '预览图';

  @override
  String get switchToList => '切换到列表';

  @override
  String get switchToGrid => '切换到网格';

  @override
  String get fetchingEpisodes => '正在获取剧集...';

  @override
  String get episodeLoadFailed => '剧集获取失败';

  @override
  String get noEpisodeData => '暂无章节数据';

  @override
  String get updatedProgress => '已更新观看进度';

  @override
  String get updateFailed => '更新失败';

  @override
  String commentCount(Object count) {
    return '评论数 $count';
  }

  @override
  String get commentLoadFailed => '评论加载失败';

  @override
  String get defaultSort => '默认';

  @override
  String get commentsAction => '评论';

  @override
  String get danmakuSource => '弹幕源:';

  @override
  String totalDanmaku(Object count) {
    return '总装填($count)条弹幕';
  }

  @override
  String get switchDanmaku => '切换弹幕';

  @override
  String get enterTitle => '请输入标题';

  @override
  String get searchResults => '搜索结果:';

  @override
  String get cancel => '取消';

  @override
  String get submit => '提交';

  @override
  String get noDanmakuEpisodes => '暂无剧集数据';

  @override
  String get close => '关闭';

  @override
  String get videoSource => '数据源';

  @override
  String get autoSelectingResource => '自动选择资源中';

  @override
  String get switchSource => '切换源';

  @override
  String get chooseLocalVideo => '选择本地视频';

  @override
  String get preparingLocalVideo => '正在准备本地视频';

  @override
  String get localVideoSource => '本地视频';

  @override
  String get videoSourceResolving => '正在解析视频源…';

  @override
  String get videoSourceReady => '资源解析成功，准备播放…';

  @override
  String get openingLocalVideo => '正在打开本地视频…';

  @override
  String get videoSourceResolutionTimedOut => '视频解析超时，请重试。';

  @override
  String get videoSourceResolutionFailed => '视频解析失败，请切换视频源重试。';

  @override
  String get localVideoNoTrack => '所选文件没有可播放的视频轨道，请选择视频文件。';

  @override
  String get localVideoValidationTimedOut => '视频校验超时。文件可能已损坏，或当前内核不支持该格式或编码。请重试或切换内核。';

  @override
  String get localVideoOpenFailed => '无法打开本地视频。文件可能无法读取、已损坏或不受当前内核支持。请选择其他文件或切换内核。';

  @override
  String get localVideoPlaybackFailed => '本地视频播放失败，请选择其他文件或切换内核。';

  @override
  String get onlineVideoPlaybackFailed => '视频播放失败，请切换视频源重试。';

  @override
  String get sourceActions => '数据源操作';

  @override
  String get openPlaybackPage => '浏览器播放页面';

  @override
  String get copySourceLink => '复制数据源链接';

  @override
  String get copied => '已复制';

  @override
  String get sourceLinkCopied => '数据源链接已复制';

  @override
  String lineLabel(Object line) {
    return '线路: $line';
  }

  @override
  String get recommendationsTitle => '相关推荐';

  @override
  String get recommendationAd => '广告';

  @override
  String get recommendationLoadFailed => '推荐数据获取失败';

  @override
  String get videoSettingsTitle => '视频设置';

  @override
  String get playbackInfoTitle => '播放信息';

  @override
  String get playbackInfoStatus => '状态';

  @override
  String get playbackInfoMediaTitle => '标题';

  @override
  String get playbackInfoEpisode => '集数';

  @override
  String get playbackInfoVideoUrl => '视频 URL';

  @override
  String get playbackInfoUserAgent => 'User-Agent';

  @override
  String get playbackInfoProgress => '进度';

  @override
  String get playbackInfoResolution => '分辨率';

  @override
  String get playbackInfoFrameRate => '帧率';

  @override
  String get playbackInfoVideoCodec => '视频编码';

  @override
  String get playbackInfoVideoBitrate => '视频码率';

  @override
  String get playbackInfoAudioCodec => '音频编码';

  @override
  String get playbackInfoAudioBitrate => '音频码率';

  @override
  String get playbackInfoAudioFormat => '音频格式';

  @override
  String get playbackInfoInputRate => '实时输入';

  @override
  String get playbackInfoIdle => '空闲';

  @override
  String get playbackInfoPlaying => '播放中';

  @override
  String get paused => '已暂停';

  @override
  String get playbackInfoCompleted => '已播完';

  @override
  String get playbackInfoSwitchingKernel => '正在切换内核';

  @override
  String get playbackInfoSoftwareDecoding => '软件解码';

  @override
  String get scheduledOff => '定时关闭';

  @override
  String minutesUnit(Object count) {
    return '$count分钟';
  }

  @override
  String hoursUnit(Object count) {
    return '$count小时';
  }

  @override
  String hoursMinutesUnit(Object hours, Object minutes) {
    return '$hours小时$minutes分钟';
  }

  @override
  String get confirm => '确定';

  @override
  String get moreSettingsBuilding => '更多设置正在施工中...';

  @override
  String get lockPlayerControls => '锁定播放控件';

  @override
  String get unlockPlayerControls => '解锁播放控件';

  @override
  String get exitFullscreen => '退出全屏';

  @override
  String skipSeconds(Object seconds) {
    return '跳过$seconds秒';
  }

  @override
  String get settings => '设置';

  @override
  String get turnOffDanmaku => '关闭弹幕';

  @override
  String get turnOnDanmaku => '开启弹幕';

  @override
  String get danmakuSettings => '弹幕设置';

  @override
  String get loginToSendDanmaku => '登录后才能发送弹幕';

  @override
  String get pause => '暂停';

  @override
  String get play => '播放';

  @override
  String get nextEpisode => '下一集';

  @override
  String get playbackRate => '倍速';

  @override
  String get sendDanmakuHint => '发送弹幕...';

  @override
  String waitToSendDanmaku(Object seconds) {
    return '请等待$seconds秒后再发…';
  }

  @override
  String get collectionPlanToWatch => '想看';

  @override
  String get collectionWatched => '看过';

  @override
  String get collectionWatching => '在看';

  @override
  String get collectionOnHold => '搁置';

  @override
  String get collectionAbandoned => '抛弃';

  @override
  String get cancelCollection => '取消收藏';

  @override
  String get searchCollection => '搜索收藏';

  @override
  String get filterCollection => '筛选收藏';

  @override
  String get collectionSortWatch => '最近';

  @override
  String get collectionKeywordHint => '输入收藏关键词';

  @override
  String get search => '搜索';

  @override
  String get imageSearch => '图片搜索';

  @override
  String get switchToUploadImage => '改为上传图片文件';

  @override
  String get switchToImageUrl => '改为输入图片 URL';

  @override
  String get searching => '搜索中...';

  @override
  String get startSearch => '开始搜索';

  @override
  String get tapToSelectImage => '点击选择图片';

  @override
  String get supportedImageFormats => '支持 JPG、PNG、WEBP 格式';

  @override
  String get imagePreviewFailed => '图片预览失败';

  @override
  String get imageSelected => '已选择图片';

  @override
  String get tapToReselectImage => '点击可重新选择图片';

  @override
  String get reselect => '重新选择';

  @override
  String get enterImageUrl => '请输入图片链接';

  @override
  String get clear => '清除';

  @override
  String get enterImageUrlToPreview => '输入图片链接后预览';

  @override
  String get imageLoadFailed => '图片加载失败';

  @override
  String get checkImageUrl => '请检查链接是否有效';

  @override
  String get recognizingImage => '正在识别图片';

  @override
  String get matchingAnimeFromImage => '请稍候，正在从截图中匹配番剧信息';

  @override
  String get imageSearchResultPlaceholder => '搜索结果将在这里展示';

  @override
  String get noImageSearchResults => '未获取到搜索结果';

  @override
  String get startImageSearchHint => '选择图片文件或输入图片链接后开始搜索';

  @override
  String get recognitionResults => '识别结果';

  @override
  String get originalAspectRatioTip => '仅支持使用原始比例番剧截图搜索结果';

  @override
  String get clearScreenshotTip => '截图应清晰，避免过度压缩或添加水印';

  @override
  String get searchEnginePoweredBy => '搜索引擎由 ';

  @override
  String get providesSupport => ' 提供支持';

  @override
  String get searchAnimeByImage => '以图搜番';

  @override
  String get searchSuggestions => '搜索建议';

  @override
  String searchResultCount(Object count) {
    return '搜索到 $count 条内容';
  }

  @override
  String get enterKeywordToSearch => '输入关键词开始搜索';

  @override
  String get searchHistory => '搜索历史';

  @override
  String get clearAll => '清除全部';

  @override
  String get delete => '删除';

  @override
  String get refreshFailedRetry => '刷新失败，请稍后重试';

  @override
  String get noData => '暂无数据';

  @override
  String get noMore => '没有更多了';

  @override
  String get loginToCollect => '登录后收藏';

  @override
  String get collectionLoadFailed => '加载失败，请稍后重试';

  @override
  String get collectionLoadMoreFailed => '加载更多失败，请稍后重试';

  @override
  String get moreMenu => '更多菜单';

  @override
  String get profileLoadFailed => '获取用户资料失败';

  @override
  String get profileExpired => '用户资料已失效';

  @override
  String get noUserProfile => '暂无用户资料';

  @override
  String get confirmLogout => '确认退出';

  @override
  String get logoutConfirmation => '确定要退出登录吗？';

  @override
  String get logout => '退出登录';

  @override
  String get playbackHistory => '播放记录';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get refreshCurrentTab => '刷新当前标签';

  @override
  String get showUserInfo => '显示用户信息';

  @override
  String get hideUserInfo => '隐藏用户信息';

  @override
  String joinedDate(Object date) {
    return '$date加入';
  }

  @override
  String get userInfoSettings => '用户信息';

  @override
  String get accountSettings => '账户设置';

  @override
  String get appAppearance => '应用与外观';

  @override
  String get themeStyle => '主题样式';

  @override
  String get playbackResources => '播放资源';

  @override
  String get sourceManagement => '数据源管理';

  @override
  String get playerSettings => '播放器设置';

  @override
  String get playerShortcuts => '播放器快捷键';

  @override
  String get playerShortcutsDescription => '在播放页面使用以下键盘快捷键控制播放器。';

  @override
  String get playerShortcutPlayPause => '播放 / 暂停';

  @override
  String get playerShortcutSeekBackward => '快退';

  @override
  String get playerShortcutSeekForward => '快进';

  @override
  String playerShortcutSeekSeconds(int seconds) {
    return '每次 $seconds 秒';
  }

  @override
  String get playerShortcutSpeedUp => '提高播放倍速';

  @override
  String get playerShortcutSpeedDown => '降低播放倍速';

  @override
  String get playerShortcutResetSpeed => '恢复 1× 播放';

  @override
  String get playerShortcutSpeedStep => '倍速调整幅度';

  @override
  String playerShortcutSpeedStepValue(String step) {
    return '每次 $step×';
  }

  @override
  String playerShortcutSeekSecondsRange(int min, int max) {
    return '请输入 $min～$max 秒的整数';
  }

  @override
  String get playerShortcutVolumeUp => '增加音量';

  @override
  String get playerShortcutVolumeDown => '减少音量';

  @override
  String get playerShortcutPressKey => '请按下按键';

  @override
  String get playerShortcutConflict => '该按键已被其他功能使用';

  @override
  String get playerShortcutEnterFullscreen => '进入全屏';

  @override
  String get playerShortcutScreenshot => '截图';

  @override
  String get playerShortcutToggleDanmaku => '开关弹幕';

  @override
  String get playerShortcutLongPressFastForward => '长按加速';

  @override
  String get playbackSettings => '播放设置';

  @override
  String get otherSettings => '其他';

  @override
  String get about => '关于';

  @override
  String get projectUpdates => '更新信息';

  @override
  String get projectWebsite => '项目官网';

  @override
  String get websiteWindowOpened => '官网已在独立窗口中打开';

  @override
  String get openWebsiteWindow => '打开官网窗口';

  @override
  String get projectUpdatesLoadFailed => '更新信息加载失败';

  @override
  String get errorLogs => '错误日志';

  @override
  String get errorLogsEmpty => '暂无日志';

  @override
  String get errorLogsLoadFailed => '加载日志失败';

  @override
  String get errorLogsClear => '清空日志';

  @override
  String get errorLogsClearConfirmation => '确定要清空日志吗？';

  @override
  String get errorLogsCopy => '复制日志';

  @override
  String get errorLogsCopied => '已复制到剪贴板';

  @override
  String get errorLogsCleared => '日志已清空';

  @override
  String get errorLogsClearFailed => '清空日志失败';

  @override
  String get errorLogsCopyFailed => '复制日志失败';

  @override
  String get errorLogsAnalyze => '分析日志文件';

  @override
  String get errorLogsOpen => '打开日志文件';

  @override
  String get errorLogsOpenFailed => '打开日志文件失败';

  @override
  String get errorLogsShareFailed => '分享日志文件失败';

  @override
  String get themeMode => '主题模式';

  @override
  String get darkMode => '深色模式';

  @override
  String get darkModeSubtitle => '深色护眼';

  @override
  String get lightMode => '浅色模式';

  @override
  String get lightModeSubtitle => '明亮清爽';

  @override
  String get followSystem => '跟随系统';

  @override
  String get autoAdapt => '自动适配';

  @override
  String get themeColor => '主题颜色';

  @override
  String get fontStyle => '字体样式';

  @override
  String get customAppFont => '自定义应用字体';

  @override
  String get customDanmakuFont => '自定义弹幕字体';

  @override
  String get followAppFont => '跟随应用字体';

  @override
  String get autoNextEpisode => '自动跳转下一集';

  @override
  String get autoNextEpisodeSubtitle => '播放完成后自动切换到下一集';

  @override
  String get adBlocker => '过滤广告';

  @override
  String get adBlockerSubtitle => '过滤视频中插入的广告切片';

  @override
  String get skipDuration => '跳过时长（秒）';

  @override
  String get skipDurationSubtitle => '用于跳过视频 OP/ED';

  @override
  String get seconds => '秒';

  @override
  String get playbackProgress => '播放进度';

  @override
  String get saveEpisodeProgress => '保存剧集进度';

  @override
  String get saveEpisodeProgressSubtitle => '播放至90%自动保存剧集进度，下次从未观看的剧集开始播放';

  @override
  String get showMiniProgressBar => '显示迷你进度条';

  @override
  String get showMiniProgressBarSubtitle => '播放器控件隐藏时，在底部显示迷你播放进度';

  @override
  String get playbackControl => '播放控制';

  @override
  String get longPressFastForwardSpeed => '长按快进速度';

  @override
  String get danmakuDisplayType => '弹幕显示类型';

  @override
  String get danmakuChineseConversion => '简繁转换';

  @override
  String get danmakuFaceAnalysis => '弹幕避让';

  @override
  String get danmakuFaceModelDownload => '下载模型';

  @override
  String get inUse => '使用中';

  @override
  String get danmakuFaceModelSelect => '使用此模型';

  @override
  String get danmakuModelApiUnknown => '暂无法确认模型的 API 版本';

  @override
  String get danmakuModelApiUnsupported => '此模型版本需要更新应用';

  @override
  String get danmakuFaceModelDeleteConfirmation => '删除这个已下载的模型？';

  @override
  String get off => '关闭';

  @override
  String get danmakuChineseToTraditional => '简体转繁体';

  @override
  String get danmakuChineseToSimplified => '繁体转简体';

  @override
  String get scrollingDanmaku => '滚动弹幕';

  @override
  String get topDanmaku => '顶部弹幕';

  @override
  String get bottomDanmaku => '底部弹幕';

  @override
  String get danmakuSourcePlatform => '弹幕来源平台';

  @override
  String get danmakuStyle => '弹幕样式';

  @override
  String get danmakuColor => '弹幕颜色';

  @override
  String get showBorder => '显示边框';

  @override
  String get fontStroke => '字体描边';

  @override
  String get showColor => '显示颜色';

  @override
  String get massiveMode => '密集模式';

  @override
  String get danmakuSpeedTitle => '弹幕速度';

  @override
  String danmakuSpeed(Object percent) {
    return '速度：$percent%';
  }

  @override
  String get opacity => '透明度';

  @override
  String get fontSize => '字体大小';

  @override
  String get fontWeight => '字体粗细';

  @override
  String get displayArea => '显示区域';

  @override
  String get logoutSuccess => '已退出登录';

  @override
  String get openAuthorizationFailed => '打开授权页面失败';

  @override
  String get loginStateLoadFailed => '加载登录状态失败';

  @override
  String get notLoggedIn => '尚未登录';

  @override
  String get loginToManageAccount => '登录后可管理账户信息、绑定 Bangumi 账号';

  @override
  String get login => '登录';

  @override
  String get error => '错误';

  @override
  String get moreActions => '更多操作';

  @override
  String get unableOpenLink => '无法打开链接';

  @override
  String get websiteLinkCopied => '网站链接已复制到剪贴板';

  @override
  String saveImageFailed(Object error) {
    return '保存图片失败: $error';
  }

  @override
  String get openInBrowser => '浏览器查看';

  @override
  String get downloadCover => '下载封面';

  @override
  String get copyWebsite => '复制网站';

  @override
  String get loginSuccess => '登录成功';

  @override
  String get welcomeTo => '欢迎来到 ';

  @override
  String get loginToManageCollection => '登录后进行收藏管理';

  @override
  String get email => '邮箱';

  @override
  String get password => '密码';

  @override
  String get enterEmail => '请输入邮箱';

  @override
  String get invalidEmail => '请输入有效邮箱';

  @override
  String get enterPassword => '请输入密码';

  @override
  String get passwordMinLength => '密码至少需要 6 位';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get forgotPassword => '忘记密码';

  @override
  String get loggingIn => '登录中...';

  @override
  String get bangumiAuthorizeLogin => 'Bangumi 授权登录';

  @override
  String get bangumi => 'Bangumi';

  @override
  String get noAccount => '还没有账号？';

  @override
  String get registerNow => '立即注册';

  @override
  String get authorizeLogin => '授权登录';

  @override
  String get registerAccount => '注册账号';

  @override
  String get registerSuccess => '注册成功';

  @override
  String get registerTitle => '注册';

  @override
  String get createAccount => '创建账号';

  @override
  String get registerSubtitle => '加入 AnimeFlow，同步你的追番体验';

  @override
  String get enterGraphicCaptcha => '请先填写图形验证码';

  @override
  String get emailCodeSent => '验证码已发送，请查收邮件';

  @override
  String get invalidEmailFormat => '邮箱格式不正确';

  @override
  String get confirmPassword => '确认密码';

  @override
  String get passwordLengthRange => '密码长度需在 6-30 位之间';

  @override
  String get enterConfirmPassword => '请再次输入密码';

  @override
  String get passwordMismatch => '两次输入的密码不一致';

  @override
  String get emailVerificationCode => '邮箱验证码';

  @override
  String get enterEmailCode => '请输入邮箱验证码';

  @override
  String get emailCodeLength => '验证码为 6 位数字';

  @override
  String get haveAccountBackToLogin => '已有账号？返回登录';

  @override
  String get accountInfo => '账户信息';

  @override
  String get thirdPartyAccounts => '第三方账号';

  @override
  String get accountActions => '账户操作';

  @override
  String get nicknameUpdated => '昵称已更新';

  @override
  String get waitingBangumiAuthorization => '正在等待 Bangumi 授权结果...';

  @override
  String get authorizing => '授权中...';

  @override
  String get bound => '已绑定';

  @override
  String get unbound => '未绑定';

  @override
  String get loading => '加载中...';

  @override
  String get bindStatusLoadFailed => '获取绑定状态失败';

  @override
  String get bindBangumiHint => '绑定 Bangumi 后可双向同步收藏数据';

  @override
  String get bindBangumiAccount => '绑定 Bangumi 账号';

  @override
  String get confirmUnbind => '确认解绑';

  @override
  String get unbindConfirmation => '确定要解绑 Bangumi 账号吗？解绑后可能影响部分功能。';

  @override
  String get confirmUnbindAction => '确定解绑';

  @override
  String get unbind => '解绑';

  @override
  String get bangumiBindSuccessHint => 'Bangumi 授权与绑定应可正常使用。';

  @override
  String get bangumiBindFailureHint => '授权或绑定 Bangumi 时，建议开启 VPN 或代理后重试。';

  @override
  String version(Object version) {
    return '版本 $version';
  }

  @override
  String get autoUpdate => '自动更新';

  @override
  String get openSource => '开源地址';

  @override
  String get unableOpenWeb => '无法打开网页';

  @override
  String get deviceUnsupportedWeb => '你的设备可能不支持此功能';

  @override
  String get thanks => '鸣谢';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get specialThanks => '特别鸣谢';

  @override
  String get thanksDescription => '感谢以下优秀的开源项目和技术支持，让 AnimeFlow 变得更好';

  @override
  String get kazumiWebViewSupport => 'Kazumi 项目提供的 WebView 技术支持';

  @override
  String get mediaKitDescription => '跨平台视频播放器，支持高质量视频播放';

  @override
  String get echHttpDescription => '提供 ECH 支持，改善图片加载体验';

  @override
  String get canvasDanmakuDescription => '弹幕插件，提供流畅的弹幕绘制';

  @override
  String get dandanplayDescription => '提供丰富的弹幕数据源';

  @override
  String get bangumiDescription => '提供番剧信息和用户数据同步服务';

  @override
  String get anime4kDescription => '超分辨率技术，提升视频画质';

  @override
  String get traceMoeDescription => '提供以图识别番功能';

  @override
  String get sponsor => '赞助';

  @override
  String get sponsorHeroTitle => '支持 AnimeFlow';

  @override
  String get sponsorHeroDescription =>
      'AnimeFlow 始终坚持免费、开源、无广告。你的每一份支持，都会用于服务器与带宽开销、持续开发与维护，让这个项目走得更远。';

  @override
  String get sponsorReasonsTitle => '你的支持用在哪里';

  @override
  String get sponsorReasonsDescription =>
      '服务器与带宽：番剧数据、插件与版本更新都依赖服务器和 CDN，赞助用于分担这些持续开销。\n持续开发与维护：修复问题、适配新平台，打磨播放器、弹幕和插件体验。\n保持纯粹：拒绝开屏广告、不售卖用户数据，赞助是让项目健康运转的最好方式。';

  @override
  String get sponsorMethodsTitle => '赞助方式';

  @override
  String get sponsorAfdian => '爱发电';

  @override
  String get sponsorAfdianDescription => '适合长期支持，可按月赞助，也能留下你的昵称。';

  @override
  String get sponsorAlipay => '支付宝';

  @override
  String get sponsorAlipayDescription => '扫码或转账，一次性支持，方便快捷。';

  @override
  String get sponsorWechat => '微信赞赏';

  @override
  String get sponsorWechatDescription => '扫码赞赏，金额随心。';

  @override
  String get sponsorGithub => 'GitHub Sponsors';

  @override
  String get sponsorGithubDescription => '面向开发者，支持按月赞助并展示在个人主页。';

  @override
  String get sponsorUnavailable => '该赞助渠道即将开放，敬请期待';

  @override
  String get sponsorFooterTitle => '感谢每一份支持';

  @override
  String get sponsorFooterDescription => '无论金额多少，都谢谢你愿意支持 AnimeFlow ❤️ 点个 Star、帮忙宣传或反馈问题，同样是最好的支持。';

  @override
  String fontRefreshFailed(Object error) {
    return '刷新失败：$error';
  }

  @override
  String get refreshFontList => '刷新字体列表';

  @override
  String get localFonts => '本地字体';

  @override
  String get importFont => '导入字体';

  @override
  String fontFormats(int limit) {
    return '支持 TTF、OTF 和 TTC 文件，单个文件最大 $limit MiB';
  }

  @override
  String fontTooLarge(int limit) {
    return '字体文件不能超过 $limit MiB';
  }

  @override
  String get fontImported => '字体已导入';

  @override
  String get invalidFontFile => '请选择有效的 TTF、OTF 或 TTC 字体文件';

  @override
  String get fontImportFailed => '导入失败，请检查文件是否可读及存储空间是否充足';

  @override
  String get fontLibrary => '字体库';

  @override
  String get currentFont => '当前字体';

  @override
  String get currentFontPreview => '当前效果';

  @override
  String get onlineFonts => '在线字体';

  @override
  String get noDownloadedFonts => '暂无已下载字体';

  @override
  String get applyFontAction => '应用';

  @override
  String get fontMirrorLabel => '字体下载线路';

  @override
  String get fontMirrorSubtitle => '用于字体列表、预览与下载';

  @override
  String get fontDelayHint => '新上架的字体可能会延迟显示';

  @override
  String get fontRestartHint => '如果字体效果没有完全显示请重启应用';

  @override
  String get noOtherFonts => '暂无其他可用字体';

  @override
  String get downloadedOrphanFonts => '本地已下载（远程已下架）';

  @override
  String get orphanFontDescription => '以下字体不再出现在远程仓库，但本地仍保留有字体文件。可在此处直接删除或继续应用。';

  @override
  String get fontListLoadFailed => '加载字体列表失败';

  @override
  String get systemFontSubtitle => '使用系统默认字体';

  @override
  String fontAuthorInfo(Object author, Object size) {
    return '$author · $size';
  }

  @override
  String get downloadFont => '下载字体';

  @override
  String get appliedFont => '已应用，点击取消使用';

  @override
  String get applyFont => '点击应用此字体';

  @override
  String get deleteDownloadedFont => '删除已下载字体';

  @override
  String get downloadFontFailedRetry => '下载失败，点击重试';

  @override
  String get deleteFont => '删除字体';

  @override
  String deleteSelectedFontConfirmation(Object fontName) {
    return '将删除「$fontName」的本地文件，并恢复为系统字体，确定继续？';
  }

  @override
  String deleteFontConfirmation(Object fontName) {
    return '确定删除「$fontName」的本地字体文件？';
  }

  @override
  String get previewLoadFailed => '预览加载失败';

  @override
  String get fontPreviewHeadline => '欢迎使用 AnimeFlow';

  @override
  String get orphanFontAvailable => '远程仓库已下架，仍可继续使用本地字体';

  @override
  String get orphanFontMissing => '本地字体文件已丢失，可在此处清理记录';

  @override
  String get confirmDelete => '确认删除';

  @override
  String deleteSourceConfirmation(Object name) {
    return '确定要删除数据源 \"$name\" 吗？此操作不可恢复。';
  }

  @override
  String get deleteSuccess => '删除成功';

  @override
  String get deleteFailed => '删除失败';

  @override
  String sourceDeleted(Object name) {
    return '数据源 \"$name\" 已被删除';
  }

  @override
  String sourceDeleteFailed(Object error, Object name) {
    return '删除数据源 \"$name\" 时发生错误：$error';
  }

  @override
  String get downloadConfig => '下载配置';

  @override
  String get addSource => '添加数据源';

  @override
  String get editSource => '编辑数据源';

  @override
  String get saveFailed => '保存失败';

  @override
  String dataSaveFailed(Object error) {
    return '数据保存失败：$error';
  }

  @override
  String get fieldRequired => '此字段不能为空';

  @override
  String get versionNumber => '版本号';

  @override
  String get versionExample => '如（1.0.0）';

  @override
  String get sourceName => '名称';

  @override
  String get sourceNameHint => '网站名称，唯一值避免与其他配置名称重复，否则将被覆盖';

  @override
  String get iconLink => '图标链接';

  @override
  String get websiteLink => '网站链接';

  @override
  String get websiteLinkHint => '网站主链接，避免以 / 结尾';

  @override
  String get searchLink => '搜索链接';

  @override
  String searchLinkHint(Object keyword) {
    return '用$keyword搜索关键字，示例：https://dm.xifanacg.com/search.html?wd=$keyword';
  }

  @override
  String get searchContentList => '搜索内容列表';

  @override
  String get searchListName => '搜索列表名称';

  @override
  String get searchListLink => '搜索列表链接';

  @override
  String get lineName => '线路名称';

  @override
  String get episodeList => '剧集列表';

  @override
  String get episode => '剧集';

  @override
  String get episodeHint => '剧集链接，从剧集列表中获取的数据的 XPath';

  @override
  String get antiCrawlerOptional => '反爬 / 验证码（可选）';

  @override
  String get enableWebViewCaptcha => '启用 WebView 验证码处理';

  @override
  String get webViewCaptchaSubtitle => '搜索触发验证码时，用 WebView 完成验证并保存 Cookie';

  @override
  String get captchaType => '验证类型';

  @override
  String get imageCaptchaManual => '图片验证码（手动输入）';

  @override
  String get autoClickCaptcha => '自动点击验证按钮';

  @override
  String get captchaImageXPath => '验证码图片 XPath';

  @override
  String get captchaImageXPathHint => 'WebView 内定位验证码图片元素';

  @override
  String get captchaInputXPath => '验证码输入框 XPath';

  @override
  String get captchaInputXPathHint => '供用户输入验证码的 input 元素';

  @override
  String get submitCaptchaXPath => '提交验证码按钮 XPath';

  @override
  String get verifyButtonXPath => '验证按钮 XPath';

  @override
  String get submitCaptchaHint => '点击后提交验证码的按钮';

  @override
  String get autoClickCaptchaHint => '检测到后自动点击的验证按钮（如「我不是机器人」）';

  @override
  String get downloadSuccess => '下载成功';

  @override
  String pluginDownloaded(Object name) {
    return '插件 \"$name\" 已下载';
  }

  @override
  String pluginDownloadFailed(Object name, Object error) {
    return '下载插件 \"$name\" 时发生错误：$error';
  }

  @override
  String get updateSuccess => '更新成功';

  @override
  String pluginUpdated(Object name, Object version) {
    return '插件 \"$name\" 已更新到版本 $version';
  }

  @override
  String pluginUpdateFailed(Object name, Object error) {
    return '更新插件 \"$name\" 时发生错误：$error';
  }

  @override
  String get sharePlugin => '分享插件';

  @override
  String get importPlugin => '导入插件';

  @override
  String pluginShareFailed(Object name, Object error) {
    return '分享插件 \"$name\" 失败：$error';
  }

  @override
  String pluginImported(Object name) {
    return '插件 \"$name\" 已导入';
  }

  @override
  String pluginImportFailed(Object error) {
    return '导入插件失败：$error';
  }

  @override
  String get copyPlugin => '复制插件';

  @override
  String get importPluginFile => '从 JSON 文件导入插件';

  @override
  String get pastePlugin => '从剪切板导入插件';

  @override
  String pluginCopied(Object name) {
    return '插件 \"$name\" 已复制到剪切板';
  }

  @override
  String pluginCopyFailed(Object name, Object error) {
    return '复制插件 \"$name\" 失败：$error';
  }

  @override
  String get downloadSources => '下载数据源';

  @override
  String get downloadSourcesSubtitle => '当前会从 GitHub 仓库中下载数据源，注意网络环境，下拉刷新数据';

  @override
  String get useMirror => '使用镜像';

  @override
  String get useMirrorSubtitle => '无法直连 GitHub 时开启，通过镜像拉取插件列表';

  @override
  String get noDataRefresh => '没有找到数据，请刷新';

  @override
  String get downloaded => '已下载';

  @override
  String get updating => '更新中…';

  @override
  String get update => '更新';

  @override
  String pluginVersionDate(Object version, Object date) {
    return '版本：$version - $date';
  }

  @override
  String get collectionSyncTitle => '收藏同步';

  @override
  String get collectionSyncDescription => '绑定后，AnimeFlow 与 Bangumi 的收藏会双向同步';

  @override
  String get collectionSyncHint => '你发现 Bangumi 和 AnimeFlow 收藏不同步时，可以点击“同步 Bangumi 收藏”进行双向同步';

  @override
  String get collectionSyncStarted => '收藏同步已开始';

  @override
  String get syncStartFailed => '启动同步失败';

  @override
  String get refreshStatus => '刷新状态';

  @override
  String get refreshStatusFailed => '刷新状态失败';

  @override
  String syncedItems(Object count) {
    return '已同步 $count 条';
  }

  @override
  String get syncInProgress => '同步进行中…';

  @override
  String get manualSync => '手动同步';

  @override
  String get syncBangumiCollection => '同步收藏';

  @override
  String get syncStatusLoadFailed => '获取同步状态失败';

  @override
  String get syncStatusIdle => '未同步';

  @override
  String get syncStatusRunning => '同步中';

  @override
  String get syncStatusSuccess => '同步完成';

  @override
  String get syncStatusFailed => '同步失败';

  @override
  String get introduction => '简介';

  @override
  String get collection => '收藏';

  @override
  String get timeline => '时间线';

  @override
  String get userInfoUnavailable => '无法查询到用户信息';

  @override
  String get timelineComingSoon => '时间线功能待实现';

  @override
  String get statistics => '统计';

  @override
  String get bio => '个人简介';

  @override
  String get location => '所在地';

  @override
  String get website => '网站';

  @override
  String get mysteriousUser => '该用户很神秘';

  @override
  String get manualSearchResource => '手动搜索资源';

  @override
  String get searchByAlias => '使用别名搜索';

  @override
  String get restoreDefaultSearchKeyword => '恢复默认关键词';

  @override
  String fetchingResource(Object website) {
    return '正在获取 $website 的资源';
  }

  @override
  String get reSearchingResource => '当前站点正在重新检索，请稍候片刻。';

  @override
  String resourceRequestFailed(Object website) {
    return '$website 请求失败';
  }

  @override
  String resourceNotFoundForSite(Object website) {
    return '$website 暂未搜到资源';
  }

  @override
  String get noPlayableSourceHint => '没有检索到可用播放源。你可以稍后重试，或切换其他站点。';

  @override
  String get searchAgain => '重新搜索';

  @override
  String get unnamedLine => '未命名线路';

  @override
  String get descending => '倒序';

  @override
  String get ascending => '升序';

  @override
  String get lineFilter => '线路筛选';

  @override
  String get allLines => '全部线路';

  @override
  String currentEpisodeCount(Object count) {
    return '当前集($count)';
  }

  @override
  String allEpisodesCount(Object count) {
    return '全集($count)';
  }

  @override
  String get noPlayableSourceForEpisode => '当前剧集暂无可用播放源';

  @override
  String get episodeNotInResultsHint => '当前选中剧集不在这些结果里。你可以切到“全部集数”手动指定资源站集数。';

  @override
  String get episodeNoSourceHint => '当前剧集没有匹配到对应播放源。';

  @override
  String get noSelectableEpisodes => '暂无可选集数';

  @override
  String get siteNoEpisodes => '当前站点没有返回可用播放集数。';

  @override
  String videoSourceLoadFailed(Object error) {
    return '获取视频源失败: $error';
  }

  @override
  String get matchLabel => '匹配度:';

  @override
  String get verificationSuccess => '验证成功';

  @override
  String get verificationRetrying => '正在重新检索，请稍候…';

  @override
  String get enterCaptcha => '请输入验证码';

  @override
  String get captchaMayBeWrong => '验证码可能有误，请重新输入';

  @override
  String siteRequiresCaptcha(Object website) {
    return '$website 需要验证码验证';
  }

  @override
  String get verify => '进行验证';

  @override
  String siteAutoVerifying(Object website) {
    return '$website 正在自动完成验证，请稍候';
  }

  @override
  String captchaVerification(Object website) {
    return '$website 验证码验证';
  }

  @override
  String get loadingCaptchaImage => '正在加载验证码图片...';

  @override
  String get imageDecodeFailed => '图片解码失败';

  @override
  String episodeNumber(Object episode) {
    return '第$episode集';
  }

  @override
  String watchedLabel(Object progress) {
    return '观看$progress';
  }

  @override
  String playEpisode(Object episode) {
    return '$episode';
  }

  @override
  String get downloadsTitle => '下载管理';

  @override
  String get downloadTasksEmpty => '暂无下载任务';

  @override
  String get downloadSelectionTitle => '下载选集';

  @override
  String get downloadResources => '下载资源';

  @override
  String get downloadSettings => '下载设置';

  @override
  String get downloadLocation => '资源下载位置';

  @override
  String get downloadLocationUnavailable => '无法获取下载位置';

  @override
  String get downloadLocationSelect => '选择下载位置';

  @override
  String get downloadLocationUnsupported => '当前设备不支持自定义下载位置';

  @override
  String get downloadLocationPermissionDenied => '请授予存储访问权限后再修改下载位置';

  @override
  String get downloadLocationNotWritable => '无法写入所选目录，请选择其他下载位置';

  @override
  String get downloadLocationSelectFailed => '修改下载位置失败，请重试';

  @override
  String get downloadDirectoryAccessLost => '下载目录访问权限已失效，请在下载设置中重新选择目录并授予权限';

  @override
  String get downloadDirectoryWriteFailed => '下载目录不可用或无法写入，请检查存储设备、剩余空间和写入权限，或在下载设置中重新选择目录';

  @override
  String get downloadDanmaku => '同时下载弹幕';

  @override
  String get downloadDanmakuDescription => '下载完成后保存本地弹幕，失败不影响视频';

  @override
  String get downloadParallelEpisodes => '同时下载剧集数';

  @override
  String get downloadParallelEpisodesDescription => '同时下载的剧集数量';

  @override
  String get downloadParallelSegments => '分片并发数';

  @override
  String get downloadParallelSegmentsDescription => '单集同时下载的视频分片数量';

  @override
  String get downloadWithDanmaku => '含弹幕';

  @override
  String get downloadWithoutDanmaku => '无弹幕';

  @override
  String get expandDownloadEpisodes => '展开剧集';

  @override
  String get collapseDownloadEpisodes => '收起剧集';

  @override
  String selectedEpisodesCount(Object count) {
    return '已选 $count 集';
  }

  @override
  String get startDownload => '开始下载';

  @override
  String get resumeDownload => '继续下载';

  @override
  String get deleteDownloadTask => '删除下载任务';

  @override
  String deleteDownloadTaskConfirmation(Object episode) {
    return '确定删除「$episode」的下载资源吗？';
  }

  @override
  String downloadTaskProgress(Object completed, Object total) {
    return '已完成 $completed/$total';
  }

  @override
  String get queued => '排队中';

  @override
  String get downloadResolving => '解析中';

  @override
  String get downloadDownloadingStatus => '下载中';

  @override
  String get downloadCompletedStatus => '已完成';

  @override
  String get downloadFailedStatus => '已失败';

  @override
  String get resetPassword => '重置密码';

  @override
  String get newPassword => '新密码';

  @override
  String get backToLogin => '返回登录';

  @override
  String get resetPasswordDescription => '通过邮箱验证码重置登录密码，每个邮箱每天仅可重置一次';

  @override
  String get passwordResetSuccess => '密码重置成功，请使用新密码登录';

  @override
  String get enterNewPassword => '请输入新密码';

  @override
  String get confirmNewPassword => '确认新密码';

  @override
  String get enterConfirmNewPassword => '请再次输入新密码';

  @override
  String get sendEmailCode => '发送验证码';

  @override
  String get enterGraphicCaptchaCode => '输入6位验证码';

  @override
  String get downloadNotificationTitle => 'AnimeFlow 下载';

  @override
  String downloadNotificationStatus(Object active, Object completed, Object total, Object speed) {
    return '正在下载 $active 个任务 · 已完成 $completed/$total · $speed';
  }

  @override
  String get downloadPauseAll => '暂停全部';

  @override
  String downloadSizeProgress(Object downloaded, Object total) {
    return '$downloaded / $total';
  }

  @override
  String get playerKernel => '播放器内核';

  @override
  String get selectPlayerKernel => '选择播放器内核';

  @override
  String get playerKernelTroubleshootingHint => '播放页无法播放或发生闪退时，可尝试切换播放器内核';

  @override
  String get playerKernelSwitchFailed => '播放器内核切换失败';

  @override
  String get playerKernelMpv => 'Mpv';

  @override
  String get playerKernelMdk => 'MDK';

  @override
  String get hardwareDecoding => '硬件解码';

  @override
  String get hardwareDecodingHint => '优先使用硬件解码；切换后会重新加载当前视频。';

  @override
  String get hardwareDecodingFailed => '切换解码模式失败';

  @override
  String get danmakuWaitingForVideo => '等待视频加载完毕...';

  @override
  String get danmakuLoading => '弹幕加载中…';

  @override
  String get danmakuSwitching => '正在切换弹幕…';

  @override
  String get collectionSaved => '收藏已保存';

  @override
  String get collectionSavedLocally => '收藏已保存，暂未同步到 Bangumi';

  @override
  String get collectionSavedPending => '收藏已保存，等待同步到 Bangumi，服务端将自动重试';

  @override
  String get collectionSavedAuthRequired => '收藏已保存，但尚未同步到 Bangumi；请重新授权后再试';

  @override
  String get collectionSavedConflict => '收藏已保存，但与 Bangumi 数据存在冲突，自动同步已暂停';

  @override
  String get collectionSavedSynced => '收藏已保存并同步到 Bangumi';

  @override
  String get collectionSelectType => '请选择收藏分类';

  @override
  String get syncConflictsTitle => '处理收藏分类冲突';

  @override
  String syncPendingSummary(int conflicts, int failed) {
    return '收藏同步：$conflicts 条冲突，$failed 条失败';
  }

  @override
  String syncConflictSides(String local, String remote) {
    return 'AnimeFlow：$local · Bangumi：$remote';
  }

  @override
  String get syncUseLocal => '已加载条目采用 AnimeFlow';

  @override
  String get syncUseRemote => '已加载条目采用 Bangumi';

  @override
  String syncSubmitSelected(int count) {
    return '提交已选 $count 项';
  }

  @override
  String get syncLoadMore => '加载更多冲突';

  @override
  String get syncNoConflicts => '当前没有待选择的冲突';

  @override
  String get syncAccepted => '选择已接收，后台正在处理。可关闭此窗口，稍后查看结果。';

  @override
  String get syncResolveFailed => '部分选择可能已接收。请刷新核对；变化的条目需重新选择。';

  @override
  String get syncRefreshRequired => '刷新后继续处理';

  @override
  String get syncWaitingConflict => '等待处理冲突';

  @override
  String get syncPartialFailed => '部分失败';

  @override
  String get syncCancelled => '已取消';

  @override
  String get syncUnknown => '未知状态，请刷新';

  @override
  String get syncRetryMessage => '同步暂时失败，服务端会自动重试。恢复后继续检查冲突。';

  @override
  String get syncBindingChanged => '账号或 Bangumi 绑定已变更，请关闭后重新打开。';

  @override
  String get syncOpenConflicts => '处理冲突';

  @override
  String syncSubject(int id) {
    return '条目 $id';
  }

  @override
  String get sectionBasic => '基础信息';

  @override
  String get sectionSearch => '搜索配置';

  @override
  String get sectionChapter => '章节配置';

  @override
  String get searchModeLabel => '搜索模式';

  @override
  String get chapterModeLabel => '章节模式';

  @override
  String get requestMethod => '请求方法';

  @override
  String get requestUrl => '请求地址';

  @override
  String get requestHeaders => '请求头（JSON）';

  @override
  String get requestQuery => '查询参数（JSON）';

  @override
  String get requestBodyType => '请求体类型';

  @override
  String get requestBody => '请求体（JSON）';

  @override
  String get bodyTypeNone => '无';

  @override
  String get bodyTypeJson => 'JSON';

  @override
  String get bodyTypeForm => '表单';

  @override
  String get apiListPath => '搜索结果列表 JSONPath';

  @override
  String get apiNamePath => '名称 JSONPath';

  @override
  String get apiSourcePath => '链接 JSONPath';

  @override
  String get chapterFormat => '响应格式';

  @override
  String get chapterFormatNested => '嵌套结构';

  @override
  String get chapterFormatDelimited => '分隔符字符串';

  @override
  String get apiRoadsPath => '线路列表 JSONPath';

  @override
  String get apiRoadNamePath => '线路名称 JSONPath';

  @override
  String get apiEpisodesPath => '剧集列表 JSONPath';

  @override
  String get apiEpisodeNamePath => '剧集名称 JSONPath';

  @override
  String get apiEpisodeUrlPath => '剧集地址 JSONPath';

  @override
  String get apiRoadNamesPath => '线路名称字段 JSONPath';

  @override
  String get apiRoadEpisodesPath => '剧集内容字段 JSONPath';

  @override
  String get apiRoadSeparator => '线路分隔符';

  @override
  String get apiEpisodeSeparator => '剧集分隔符';

  @override
  String get apiFieldSeparator => '字段分隔符';

  @override
  String get sectionPlayback => '播放配置';

  @override
  String get playbackModeLabel => '播放模式';

  @override
  String get playbackUrlPath => '播放地址 JSONPath';

  @override
  String get playbackRoadVariables => '线路变量（JSON）';

  @override
  String get playbackEpisodeVariables => '剧集变量（JSON）';

  @override
  String get apiVariables => '变量（JSON）';

  @override
  String get apiEpisodePage => '启用播放页模板';

  @override
  String get apiEpisodePageUrl => '播放页地址模板';

  @override
  String get apiEpisodePageQuery => '播放页查询参数（JSON）';

  @override
  String get captchaDetectType => '验证页检测方式';

  @override
  String get captchaDetectValue => '验证页检测内容';

  @override
  String get captchaPageUrl => '验证页地址';

  @override
  String get captchaDetectText => '文本';

  @override
  String get captchaDetectRegex => '正则';

  @override
  String get invalidJsonFormat => 'JSON 格式不正确';

  @override
  String pluginRequiresNewerClient(Object name) {
    return '插件 \"$name\" 需要更新 AnimeFlow 后才能使用';
  }

  @override
  String get pluginNeedsNewerClient => '需要更新客户端';

  @override
  String get voiceActorsTitle => '声优';

  @override
  String get noVoiceActors => '暂无声优信息';

  @override
  String voiceActorCareers(String careers) {
    return '职业：$careers';
  }

  @override
  String get voiceActorCareerSeiyu => '声优';

  @override
  String get voiceActorCareerActor => '演员';

  @override
  String get voiceActorCareerArtist => '艺人';

  @override
  String get clearImageCache => '清除图片缓存';

  @override
  String get clearImageCacheTitle => '清除图片缓存？';

  @override
  String get clearImageCacheDescription => '图片会在下次加载时重新下载。视频、记录和设置不会删除。';

  @override
  String get imageCacheCalculating => '正在统计…';

  @override
  String get imageCacheClearing => '正在清除…';

  @override
  String get imageCacheSizeFailed => '统计失败，请重试';

  @override
  String get imageCacheCleared => '图片缓存已清除';

  @override
  String get imageCacheClearFailed => '清除失败，请稍后重试';

  @override
  String get popularAnimeUpdateAvailable => '热门动画有更新，点击刷新';

  @override
  String get cacheUsageTitle => '缓存总大小';

  @override
  String get imageCacheLabel => '图片';

  @override
  String get animeInfoCacheLabel => '条目详情';

  @override
  String get userDataCacheLabel => '用户数据';

  @override
  String get cacheSelectAll => '全选';

  @override
  String get cacheDeselectAll => '取消全选';

  @override
  String get cacheSelectedSize => '已选缓存';

  @override
  String get clearSelectedCache => '清理所选';

  @override
  String get clearSelectedCacheTitle => '清理所选缓存？';

  @override
  String get clearSelectedCacheDescription => '缓存会在下次使用时重新加载。下载的视频、观看记录和设置会保留。';

  @override
  String get selectedCacheCleared => '所选缓存已清理';

  @override
  String get selectedCacheClearFailed => '部分缓存清理失败，请重试';

  @override
  String get rulesMirrorLabel => '规则下载线路';

  @override
  String get rulesMirrorSubtitle => '用于规则列表、下载与更新';

  @override
  String get updateDownloadRoute => '下载线路';

  @override
  String get updateDownloadRouteHint => '您可以在下方选择下载线路';

  @override
  String get updatesHeroTitle => '每一次更新，\n都让体验更进一步。';

  @override
  String get updatesHeroSubtitle => '查看 AnimeFlow 的版本记录与改进';

  @override
  String get latest => '最新';

  @override
  String get updatesHistory => '历史版本';

  @override
  String get updatesScrollHint => '向下滚动查看更多';

  @override
  String get updatesErrorTitle => '暂时无法获取更新';

  @override
  String get updatesErrorHint => '请检查网络连接，然后重试';

  @override
  String get updatesEmptyTitle => '还没有更新记录';

  @override
  String get updatesEmptyHint => '有新版本时，更新信息会显示在这里';

  @override
  String get updatesNoNotes => '暂无更新说明';

  @override
  String get updatesViewGithub => '查看 GitHub 版本';

  @override
  String get introWelcome => '今天，追哪部？';

  @override
  String get introAbout => '在 AnimeFlow 看每周新番，收藏想看的作品。下次打开，从上次停下的地方接着看。';

  @override
  String get introStationWelcome => '欢迎';

  @override
  String get introStationSources => '播放源';

  @override
  String get introStationAccount => '账号';

  @override
  String get introWatchlist => '收藏清单';

  @override
  String get introResume => '接着看';

  @override
  String get introScheduleHint => '按播出日期，看看今天有哪些新番更新。';

  @override
  String get introWatchlistHint => '遇到想看的作品，先收进清单。';

  @override
  String get introResumeHint => '再次打开剧集，从上次停下的地方继续。';

  @override
  String get introStart => '开始使用';

  @override
  String get introRules => '选几个常看的站点';

  @override
  String get introRulesBody => '下载对应规则后，就能从这些站点查找剧集。也可以稍后在设置里添加。';

  @override
  String get introNoRules => '还没下载规则';

  @override
  String get introNoRulesBody => '至少需要一条规则才能查找可播放的剧集。你也可以稍后在设置里添加规则。';

  @override
  String get introRulesLater => '稍后下载';

  @override
  String get introChooseRules => '返回选择';

  @override
  String get introNext => '下一步';

  @override
  String get introAccount => '带上你的追番清单';

  @override
  String get introAccountBody => '登录后可以在不同设备上同步收藏。想先看看？游客也能直接看番。';

  @override
  String get introGuest => '以游客身份进入';
}

/// The translations for Chinese, as used in Hong Kong, using the Han script (`zh_Hant_HK`).
class AppLocalizationsZhHantHk extends AppLocalizationsZh {
  AppLocalizationsZhHantHk() : super('zh_Hant_HK');

  @override
  String get introExit => '退出';

  @override
  String get upscaleTitle => '超解析度';

  @override
  String get upscaleLightweight => '輕量檔';

  @override
  String get upscaleEfficiency => '效率檔';

  @override
  String get upscaleQuality => '品質檔';

  @override
  String get upscaleLowPower => '低功耗';

  @override
  String get pressBackAgainToExit => '再按一次返回鍵退出應用程式';

  @override
  String get defaultCollectionCategory => '預設收藏分類';

  @override
  String get defaultCollectionCategoryDescription => '選擇開啟我的收藏時顯示的分類。';

  @override
  String get pageSettings => '頁面設定';

  @override
  String get startupPage => '啟動預設頁面';

  @override
  String get startupPageDescription => '選擇應用程式啟動時預設顯示的頁面，下次啟動時生效。';

  @override
  String get wallpaperImageSize => '圖片尺寸';

  @override
  String get wallpaperBackdrop => '橫向劇照';

  @override
  String get wallpaperPoster => '直向海報';

  @override
  String wallpaperImageCount(int count) {
    return '共 $count 張圖片';
  }

  @override
  String get favoriteWallpapers => '收藏桌布';

  @override
  String get favoriteWallpapersSubtitle => '把喜歡的畫面，留在這裡。';

  @override
  String favoriteWallpapersCount(int count) {
    return '$count 個番劇';
  }

  @override
  String get favoriteWallpapersEmpty => '還沒有收藏的桌布';

  @override
  String favoriteWallpapersRemoveConfirm(String name) {
    return '確定取消收藏「$name」嗎？';
  }

  @override
  String get favoriteWallpapersEmptyHint => '在桌布詳情中收藏喜歡的畫面';

  @override
  String get favoriteWallpapersExplore => '去探索';

  @override
  String get favoriteWallpapersLoadMore => '載入更多';

  @override
  String get wallpaperDownload => '下載桌布';

  @override
  String get wallpaperShare => '分享';

  @override
  String get wallpaperCopyLink => '複製連結';

  @override
  String get wallpaperMore => '更多桌布';

  @override
  String get wallpaperViewAnime => '查看動畫';

  @override
  String get wallpaperPrevious => '上一張';

  @override
  String get wallpaperNext => '下一張';

  @override
  String wallpaperThumbnail(int index) {
    return '第 $index 張圖片';
  }

  @override
  String get wallpaperActionFailed => '操作失敗，請重試';

  @override
  String get wallpapers => '壁紙';

  @override
  String get changePassword => '修改密碼';

  @override
  String get oldPassword => '舊密碼';

  @override
  String get enterOldPassword => '請輸入舊密碼';

  @override
  String get changePasswordDescription => '修改成功後，所有裝置的登入工作階段都會失效，請使用新密碼重新登入。';

  @override
  String get passwordChangeSuccess => '密碼修改成功，請使用新密碼重新登入';

  @override
  String get passwordChangeFailed => '修改密碼失敗，請重試';

  @override
  String get generalSettingsTitle => '一般設定';

  @override
  String get languageLabel => '語言';

  @override
  String get echImageLoading => 'ECH 圖片載入優化';

  @override
  String get echImageLoadingDescription => '透過 ECH 存取已設定網域的圖片';

  @override
  String get echImageRoute => 'ECH 圖片連線';

  @override
  String get echImageRouteHint => '新增需要透過 ECH 存取的圖片網域。每個網域可分別設定固定 IP，留空時使用 DNS 解析。網域須發布可用的 ECH 設定。';

  @override
  String get echImageAddHost => '新增網域';

  @override
  String get echImageDuplicateHost => '網域不能重複';

  @override
  String get echImageHost => '圖片網域';

  @override
  String get echImageFixedIp => '固定 IP';

  @override
  String get echImageAddIp => '新增 IP';

  @override
  String get echImageSave => '儲存';

  @override
  String get echImageRestoreDefaults => '還原預設值';

  @override
  String get echImageRestartRequired => '變更將在重新啟動應用程式後生效。';

  @override
  String get echImageAutomaticIp => '自動解析 IP';

  @override
  String get echImageInvalidHost => '請輸入有效網域，不含協定或路徑';

  @override
  String get echImageIpRequired => 'IP 不能留空';

  @override
  String get echImageInvalidIp => '請輸入有效的 IPv4 或 IPv6 位址';

  @override
  String get selectLanguageTooltip => '選擇語言';

  @override
  String get simplifiedChinese => '簡體中文';

  @override
  String get traditionalChineseTaiwan => '繁體中文（台灣）';

  @override
  String get traditionalChineseHongKong => '繁體中文（香港）';

  @override
  String get englishLanguage => 'English';

  @override
  String get recommend => '推薦';

  @override
  String get mine => '我的';

  @override
  String get anime => '動畫';

  @override
  String get community => '社區';

  @override
  String get searchAnimeHint => '搜尋動畫番組...';

  @override
  String get viewMore => '查看更多';

  @override
  String watchedProgress(Object episode, Object progress) {
    return '看到$episode話 $progress';
  }

  @override
  String get popularAnimeTitle => '熱門動畫';

  @override
  String get fitAuto => '自動填充';

  @override
  String get fitCrop => '裁切填充';

  @override
  String get fitStretch => '拉伸填充';

  @override
  String get buffering => '正在緩衝...';

  @override
  String get loadFailed => '載入失敗';

  @override
  String get updateAvailable => '有版本更新';

  @override
  String get disableAutoUpdate => '取消自動更新';

  @override
  String get updateLater => '稍後更新';

  @override
  String get cancelDownload => '取消下載';

  @override
  String get updateNow => '立即更新';

  @override
  String get updateDownloadHint => '安裝包會在 GitHub 儲存庫中下載，部分地區網路速度較慢，請使用代理改善網路';

  @override
  String get downloading => '正在下載...';

  @override
  String get selectDownloadSource => '請選擇下載地址:';

  @override
  String get checkForUpdates => '檢查更新';

  @override
  String get checkingForUpdates => '正在檢查更新…';

  @override
  String get latestVersion => '目前已是最新版本';

  @override
  String get downloadFailed => '下載失敗';

  @override
  String updateDownloadFailed(Object error) {
    return '更新下載失敗: $error';
  }

  @override
  String get downloadCancelled => '下載已取消';

  @override
  String get downloadCancelledMessage => '已取消下載';

  @override
  String get downloadComplete => '下載完成';

  @override
  String get packageDownloaded => '安裝包已下載完成';

  @override
  String get openFailed => '開啟失敗';

  @override
  String openFileManagerFailed(Object error) {
    return '無法開啟檔案管理器: $error';
  }

  @override
  String get openPackageFolder => '開啟安裝包資料夾';

  @override
  String get openSourceLicense => '開源授權條款';

  @override
  String get noLicenseInfo => '暫無授權資訊';

  @override
  String get reload => '重新載入';

  @override
  String get todayBroadcast => '今日放送';

  @override
  String get animeScheduleTitle => '新番時間表';

  @override
  String get back => '返回';

  @override
  String get monday => '星期一';

  @override
  String get tuesday => '星期二';

  @override
  String get wednesday => '星期三';

  @override
  String get thursday => '星期四';

  @override
  String get friday => '星期五';

  @override
  String get saturday => '星期六';

  @override
  String get sunday => '星期日';

  @override
  String releaseCount(Object count) {
    return '$count 集';
  }

  @override
  String noUpdatesOnWeekday(Object weekday) {
    return '$weekday沒有番劇更新';
  }

  @override
  String get animeCount => '番劇數量';

  @override
  String get totalWatchers => '總觀看人數';

  @override
  String get communityOnlineTitle => '社區在線';

  @override
  String get communityOnlineSubtitle => '因為熱愛而相聚 · 與更多同好一起看番';

  @override
  String get communityOnlineVersionNotice => '社區在線僅展示 2.6.0+版本 的在線使用者';

  @override
  String get communityConnectionConnected => '已連接 · 即時更新';

  @override
  String get communityConnectionConnecting => '連接中';

  @override
  String get communityConnectionReconnecting => '重連中';

  @override
  String get communityConnectionError => '連接失敗';

  @override
  String get communityConnectionDisconnected => '未連接';

  @override
  String get communityConnectionRetry => '重試連接';

  @override
  String get watchingAnimeTitle => '正在觀看的番劇';

  @override
  String watchingAnimeSummary(Object count, Object viewers) {
    return '共 $count 部 · $viewers 人正在觀看';
  }

  @override
  String communityOnlineSummary(Object total, Object anonymous, Object loggedIn) {
    return '總在線 $total 人 · 匿名 $anonymous · 登入 $loggedIn';
  }

  @override
  String get totalOnlineUsers => '總人數';

  @override
  String get anonymousUsers => '匿名';

  @override
  String get loggedInUsers => '登入';

  @override
  String watchingPeople(Object count) {
    return '$count 人在看';
  }

  @override
  String get noUsersWatchingAnime => '目前還沒有使用者正在觀看番劇';

  @override
  String get averageRating => '平均評分';

  @override
  String calendarSummary(Object weekday, Object releases, Object viewers) {
    return '週$weekday上映$releases部,共$viewers人收看';
  }

  @override
  String get noUpdatesToday => '今日沒有番劇更新';

  @override
  String get forumUnderConstruction => '施工中...';

  @override
  String get rankingTitle => '排行榜';

  @override
  String get allYears => '全部年份';

  @override
  String get allMonths => '全部月份';

  @override
  String get all => '全部';

  @override
  String yearSuffix(Object year) {
    return '$year年';
  }

  @override
  String monthSuffix(Object month) {
    return '$month月';
  }

  @override
  String get sortRank => '排名';

  @override
  String get sortTrends => '熱門';

  @override
  String get sortDate => '日期';

  @override
  String get filter => '篩選';

  @override
  String get resetFilters => '重設';

  @override
  String get filterWallpapers => '篩選壁紙';

  @override
  String get sortLabel => '排序方式';

  @override
  String get wallpaperKeywordHint => '輸入番劇關鍵詞';

  @override
  String get rankingEnd => '到底了';

  @override
  String rankingLoadFailed(Object error) {
    return '載入失敗: $error';
  }

  @override
  String get retry => '重試';

  @override
  String get tagsTitle => '標籤';

  @override
  String get detailsTitle => '詳情';

  @override
  String get charactersTitle => '角色';

  @override
  String get charactersLoadFailed => '載入角色資訊失敗';

  @override
  String get noCharacters => '暫無角色資訊';

  @override
  String get characterWorks => '出演作品';

  @override
  String get backToTop => '返回頂部';

  @override
  String get noComments => '暫無吐槽';

  @override
  String get characterWorksLoadFailed => '載入出演作品失敗';

  @override
  String get noCharacterWorks => '暫無出演作品';

  @override
  String get viewDetails => '查看詳情';

  @override
  String get producersTitle => '製作人';

  @override
  String get relatedTitle => '關聯條目';

  @override
  String get commentsTitle => '評論';

  @override
  String episodeCount(Object count) {
    return '全$count集';
  }

  @override
  String get confirmAllWatched => '確認全部看過';

  @override
  String get confirmAllWatchedMessage => '確定要將此番劇的全部劇集標記為看過嗎？';

  @override
  String get markAllWatchedSuccess => '已將全部劇集標記為看過';

  @override
  String loadedEpisodes(Object count) {
    return '已載入 $count 集';
  }

  @override
  String get allWatched => '全部看過';

  @override
  String yourRating(Object rating) {
    return '你的評分:$rating';
  }

  @override
  String ratingCount(Object count) {
    return '($count)人評分';
  }

  @override
  String collectionCount(Object count) {
    return '$count收藏/';
  }

  @override
  String watchingCount(Object count) {
    return '$count在看/';
  }

  @override
  String droppedCount(Object count) {
    return '$count放棄';
  }

  @override
  String get pleaseLogin => '請先登入';

  @override
  String get loginBeforeDanmaku => '請先登入後再發送彈幕';

  @override
  String get tip => '提示';

  @override
  String get danmakuSent => '彈幕發送成功';

  @override
  String get danmakuUnsupported => '目前狀態不支援發送彈幕';

  @override
  String get episodeSelection => '選集';

  @override
  String get subjectStillsTitle => '預覽圖';

  @override
  String get switchToList => '切換至列表';

  @override
  String get switchToGrid => '切換至網格';

  @override
  String get fetchingEpisodes => '正在載入劇集...';

  @override
  String get episodeLoadFailed => '劇集載入失敗';

  @override
  String get noEpisodeData => '暫無劇集資料';

  @override
  String get updatedProgress => '已更新觀看進度';

  @override
  String get updateFailed => '更新失敗';

  @override
  String commentCount(Object count) {
    return '評論數 $count';
  }

  @override
  String get commentLoadFailed => '評論載入失敗';

  @override
  String get defaultSort => '預設';

  @override
  String get commentsAction => '評論';

  @override
  String get danmakuSource => '彈幕來源:';

  @override
  String totalDanmaku(Object count) {
    return '總載入($count)條彈幕';
  }

  @override
  String get switchDanmaku => '切換彈幕';

  @override
  String get enterTitle => '請輸入標題';

  @override
  String get searchResults => '搜尋結果:';

  @override
  String get cancel => '取消';

  @override
  String get submit => '提交';

  @override
  String get noDanmakuEpisodes => '暫無劇集資料';

  @override
  String get close => '關閉';

  @override
  String get videoSource => '資料源';

  @override
  String get autoSelectingResource => '正在自動選擇資源';

  @override
  String get switchSource => '切換來源';

  @override
  String get chooseLocalVideo => '選擇本機影片';

  @override
  String get preparingLocalVideo => '正在準備本機影片';

  @override
  String get localVideoSource => '本機影片';

  @override
  String get videoSourceResolving => '正在解析影片來源…';

  @override
  String get videoSourceReady => '來源解析完成，正在準備播放…';

  @override
  String get openingLocalVideo => '正在開啟本機影片…';

  @override
  String get videoSourceResolutionTimedOut => '影片解析逾時，請重試。';

  @override
  String get videoSourceResolutionFailed => '影片解析失敗，請切換影片來源後重試。';

  @override
  String get localVideoNoTrack => '所選檔案沒有可播放的視訊軌，請選擇影片檔案。';

  @override
  String get localVideoValidationTimedOut => '檢查影片逾時。檔案可能已損毀，或目前的播放器核心不支援該格式或編碼。請重試或切換核心。';

  @override
  String get localVideoOpenFailed => '無法開啟本機影片。檔案可能無法讀取、已損毀，或目前的播放器核心不支援。請選擇其他檔案或切換核心。';

  @override
  String get localVideoPlaybackFailed => '本機影片播放失敗，請選擇其他檔案或切換播放器核心。';

  @override
  String get onlineVideoPlaybackFailed => '影片播放失敗，請切換影片來源後重試。';

  @override
  String get sourceActions => '資料源操作';

  @override
  String get openPlaybackPage => '在瀏覽器開啟播放頁面';

  @override
  String get copySourceLink => '複製資料源連結';

  @override
  String get copied => '已複製';

  @override
  String get sourceLinkCopied => '資料源連結已複製';

  @override
  String lineLabel(Object line) {
    return '線路: $line';
  }

  @override
  String get recommendationsTitle => '相關推薦';

  @override
  String get recommendationAd => '廣告';

  @override
  String get recommendationLoadFailed => '推薦資料載入失敗';

  @override
  String get videoSettingsTitle => '影片設定';

  @override
  String get playbackInfoTitle => '播放資訊';

  @override
  String get playbackInfoStatus => '狀態';

  @override
  String get playbackInfoMediaTitle => '標題';

  @override
  String get playbackInfoEpisode => '集數';

  @override
  String get playbackInfoVideoUrl => '影片 URL';

  @override
  String get playbackInfoUserAgent => 'User-Agent';

  @override
  String get playbackInfoProgress => '進度';

  @override
  String get playbackInfoResolution => '解像度';

  @override
  String get playbackInfoFrameRate => '幀率';

  @override
  String get playbackInfoVideoCodec => '影片編碼';

  @override
  String get playbackInfoVideoBitrate => '影片位元率';

  @override
  String get playbackInfoAudioCodec => '音訊編碼';

  @override
  String get playbackInfoAudioBitrate => '音訊位元率';

  @override
  String get playbackInfoAudioFormat => '音訊格式';

  @override
  String get playbackInfoInputRate => '即時輸入';

  @override
  String get playbackInfoIdle => '閒置';

  @override
  String get playbackInfoPlaying => '播放中';

  @override
  String get paused => '已暫停';

  @override
  String get playbackInfoCompleted => '已播畢';

  @override
  String get playbackInfoSwitchingKernel => '正在切換內核';

  @override
  String get playbackInfoSoftwareDecoding => '軟件解碼';

  @override
  String get scheduledOff => '定時關閉';

  @override
  String minutesUnit(Object count) {
    return '$count分鐘';
  }

  @override
  String hoursUnit(Object count) {
    return '$count小時';
  }

  @override
  String hoursMinutesUnit(Object hours, Object minutes) {
    return '$hours小時$minutes分鐘';
  }

  @override
  String get confirm => '確定';

  @override
  String get moreSettingsBuilding => '更多設定正在施工中...';

  @override
  String get lockPlayerControls => '鎖定播放控制項';

  @override
  String get unlockPlayerControls => '解鎖播放控制項';

  @override
  String get exitFullscreen => '退出全螢幕';

  @override
  String skipSeconds(Object seconds) {
    return '跳過$seconds秒';
  }

  @override
  String get settings => '設定';

  @override
  String get turnOffDanmaku => '關閉彈幕';

  @override
  String get turnOnDanmaku => '開啟彈幕';

  @override
  String get danmakuSettings => '彈幕設定';

  @override
  String get loginToSendDanmaku => '登入後才能發送彈幕';

  @override
  String get pause => '暫停';

  @override
  String get play => '播放';

  @override
  String get nextEpisode => '下一集';

  @override
  String get playbackRate => '倍速';

  @override
  String get sendDanmakuHint => '發送彈幕...';

  @override
  String waitToSendDanmaku(Object seconds) {
    return '請等待$seconds秒後再發…';
  }

  @override
  String get collectionPlanToWatch => '想看';

  @override
  String get collectionWatched => '看過';

  @override
  String get collectionWatching => '在看';

  @override
  String get collectionOnHold => '擱置';

  @override
  String get collectionAbandoned => '拋棄';

  @override
  String get cancelCollection => '取消收藏';

  @override
  String get searchCollection => '搜尋收藏';

  @override
  String get filterCollection => '篩選收藏';

  @override
  String get collectionSortWatch => '最近';

  @override
  String get collectionKeywordHint => '輸入收藏關鍵字';

  @override
  String get search => '搜尋';

  @override
  String get imageSearch => '圖片搜尋';

  @override
  String get switchToUploadImage => '改為上傳圖片檔案';

  @override
  String get switchToImageUrl => '改為輸入圖片 URL';

  @override
  String get searching => '搜尋中...';

  @override
  String get startSearch => '開始搜尋';

  @override
  String get tapToSelectImage => '按一下選擇圖片';

  @override
  String get supportedImageFormats => '支援 JPG、PNG、WEBP 格式';

  @override
  String get imagePreviewFailed => '圖片預覽失敗';

  @override
  String get imageSelected => '已選擇圖片';

  @override
  String get tapToReselectImage => '按一下可重新選擇圖片';

  @override
  String get reselect => '重新選擇';

  @override
  String get enterImageUrl => '請輸入圖片連結';

  @override
  String get clear => '清除';

  @override
  String get enterImageUrlToPreview => '輸入圖片連結後預覽';

  @override
  String get imageLoadFailed => '圖片載入失敗';

  @override
  String get checkImageUrl => '請檢查連結是否有效';

  @override
  String get recognizingImage => '正在辨識圖片';

  @override
  String get matchingAnimeFromImage => '請稍候，正在從截圖中匹配番劇資訊';

  @override
  String get imageSearchResultPlaceholder => '搜尋結果將在這裡顯示';

  @override
  String get noImageSearchResults => '未取得搜尋結果';

  @override
  String get startImageSearchHint => '選擇圖片檔案或輸入圖片連結後開始搜尋';

  @override
  String get recognitionResults => '辨識結果';

  @override
  String get originalAspectRatioTip => '僅支援使用原始比例番劇截圖搜尋結果';

  @override
  String get clearScreenshotTip => '截圖應清晰，避免過度壓縮或新增浮水印';

  @override
  String get searchEnginePoweredBy => '搜尋引擎由 ';

  @override
  String get providesSupport => ' 提供支援';

  @override
  String get searchAnimeByImage => '以圖搜番';

  @override
  String get searchSuggestions => '搜尋建議';

  @override
  String searchResultCount(Object count) {
    return '搜尋到 $count 筆內容';
  }

  @override
  String get enterKeywordToSearch => '輸入關鍵字開始搜尋';

  @override
  String get searchHistory => '搜尋記錄';

  @override
  String get clearAll => '全部清除';

  @override
  String get delete => '刪除';

  @override
  String get refreshFailedRetry => '重新整理失敗，請稍後再試';

  @override
  String get noData => '暫無資料';

  @override
  String get noMore => '沒有更多了';

  @override
  String get loginToCollect => '登入後收藏';

  @override
  String get collectionLoadFailed => '載入失敗，請稍後再試';

  @override
  String get collectionLoadMoreFailed => '載入更多失敗，請稍後再試';

  @override
  String get moreMenu => '更多選單';

  @override
  String get profileLoadFailed => '取得使用者資料失敗';

  @override
  String get profileExpired => '使用者資料已失效';

  @override
  String get noUserProfile => '暫無使用者資料';

  @override
  String get confirmLogout => '確認登出';

  @override
  String get logoutConfirmation => '確定要登出嗎？';

  @override
  String get logout => '登出';

  @override
  String get playbackHistory => '播放記錄';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get refreshCurrentTab => '重新整理目前標籤';

  @override
  String get showUserInfo => '顯示使用者資訊';

  @override
  String get hideUserInfo => '隱藏使用者資訊';

  @override
  String joinedDate(Object date) {
    return '$date加入';
  }

  @override
  String get userInfoSettings => '使用者資訊';

  @override
  String get accountSettings => '帳戶設定';

  @override
  String get appAppearance => '應用程式與外觀';

  @override
  String get themeStyle => '主題樣式';

  @override
  String get playbackResources => '播放資源';

  @override
  String get sourceManagement => '資料來源管理';

  @override
  String get playerSettings => '播放器設定';

  @override
  String get playerShortcuts => '播放器快捷鍵';

  @override
  String get playerShortcutsDescription => '在播放頁面使用以下鍵盤快捷鍵控制播放器。';

  @override
  String get playerShortcutPlayPause => '播放 / 暫停';

  @override
  String get playerShortcutSeekBackward => '快退';

  @override
  String get playerShortcutSeekForward => '快進';

  @override
  String playerShortcutSeekSeconds(int seconds) {
    return '每次 $seconds 秒';
  }

  @override
  String get playerShortcutSpeedUp => '提高播放倍速';

  @override
  String get playerShortcutSpeedDown => '降低播放倍速';

  @override
  String get playerShortcutResetSpeed => '恢復 1× 播放';

  @override
  String get playerShortcutSpeedStep => '倍速調整幅度';

  @override
  String playerShortcutSpeedStepValue(String step) {
    return '每次 $step×';
  }

  @override
  String playerShortcutSeekSecondsRange(int min, int max) {
    return '請輸入 $min～$max 秒的整數';
  }

  @override
  String get playerShortcutVolumeUp => '增加音量';

  @override
  String get playerShortcutVolumeDown => '減少音量';

  @override
  String get playerShortcutPressKey => '請按下按鍵';

  @override
  String get playerShortcutConflict => '該按鍵已被其他功能使用';

  @override
  String get playerShortcutEnterFullscreen => '進入全螢幕';

  @override
  String get playerShortcutScreenshot => '截圖';

  @override
  String get playerShortcutToggleDanmaku => '開關彈幕';

  @override
  String get playerShortcutLongPressFastForward => '長按加速';

  @override
  String get playbackSettings => '播放設定';

  @override
  String get otherSettings => '其他';

  @override
  String get about => '關於';

  @override
  String get projectUpdates => '更新資訊';

  @override
  String get projectWebsite => '項目官網';

  @override
  String get websiteWindowOpened => '官網已在獨立視窗中開啟';

  @override
  String get openWebsiteWindow => '開啟官網視窗';

  @override
  String get projectUpdatesLoadFailed => '更新資訊載入失敗';

  @override
  String get errorLogs => '錯誤日誌';

  @override
  String get errorLogsEmpty => '暫無日誌';

  @override
  String get errorLogsLoadFailed => '載入日誌失敗';

  @override
  String get errorLogsClear => '清空日誌';

  @override
  String get errorLogsClearConfirmation => '確定要清空日誌嗎？';

  @override
  String get errorLogsCopy => '複製日誌';

  @override
  String get errorLogsCopied => '已複製到剪貼簿';

  @override
  String get errorLogsCleared => '日誌已清空';

  @override
  String get errorLogsClearFailed => '清空日誌失敗';

  @override
  String get errorLogsCopyFailed => '複製日誌失敗';

  @override
  String get errorLogsAnalyze => '分析日誌檔案';

  @override
  String get errorLogsOpen => '開啟日誌檔案';

  @override
  String get errorLogsOpenFailed => '開啟日誌檔案失敗';

  @override
  String get errorLogsShareFailed => '分享日誌檔案失敗';

  @override
  String get themeMode => '主題模式';

  @override
  String get darkMode => '深色模式';

  @override
  String get darkModeSubtitle => '深色護眼';

  @override
  String get lightMode => '淺色模式';

  @override
  String get lightModeSubtitle => '明亮清爽';

  @override
  String get followSystem => '跟隨系統';

  @override
  String get autoAdapt => '自動適配';

  @override
  String get themeColor => '主題顏色';

  @override
  String get fontStyle => '字型樣式';

  @override
  String get customAppFont => '自訂應用程式字型';

  @override
  String get customDanmakuFont => '自訂彈幕字型';

  @override
  String get followAppFont => '跟隨應用程式字型';

  @override
  String get autoNextEpisode => '自動跳轉下一集';

  @override
  String get autoNextEpisodeSubtitle => '播放完成後自動切換到下一集';

  @override
  String get adBlocker => '過濾廣告';

  @override
  String get adBlockerSubtitle => '過濾影片中插入的廣告片段';

  @override
  String get skipDuration => '跳過時長（秒）';

  @override
  String get skipDurationSubtitle => '用於跳過影片 OP/ED';

  @override
  String get seconds => '秒';

  @override
  String get playbackProgress => '播放進度';

  @override
  String get saveEpisodeProgress => '儲存劇集進度';

  @override
  String get saveEpisodeProgressSubtitle => '播放至90%自動儲存劇集進度，下次從未觀看的劇集開始播放';

  @override
  String get showMiniProgressBar => '顯示迷你進度條';

  @override
  String get showMiniProgressBarSubtitle => '播放器控制項隱藏時，在底部顯示迷你播放進度';

  @override
  String get playbackControl => '播放控制';

  @override
  String get longPressFastForwardSpeed => '長按快進速度';

  @override
  String get danmakuDisplayType => '彈幕顯示類型';

  @override
  String get danmakuChineseConversion => '簡繁轉換';

  @override
  String get danmakuFaceAnalysis => '彈幕避讓';

  @override
  String get danmakuFaceModelDownload => '下載模型';

  @override
  String get inUse => '使用中';

  @override
  String get danmakuFaceModelSelect => '使用此模型';

  @override
  String get danmakuModelApiUnknown => '暫時無法確認模型的 API 版本';

  @override
  String get danmakuModelApiUnsupported => '此模型版本需要更新應用程式';

  @override
  String get danmakuFaceModelDeleteConfirmation => '刪除這個已下載的模型？';

  @override
  String get off => '關閉';

  @override
  String get danmakuChineseToTraditional => '簡體轉繁體';

  @override
  String get danmakuChineseToSimplified => '繁體轉簡體';

  @override
  String get scrollingDanmaku => '滾動彈幕';

  @override
  String get topDanmaku => '頂部彈幕';

  @override
  String get bottomDanmaku => '底部彈幕';

  @override
  String get danmakuSourcePlatform => '彈幕來源平台';

  @override
  String get danmakuStyle => '彈幕樣式';

  @override
  String get danmakuColor => '彈幕顏色';

  @override
  String get showBorder => '顯示邊框';

  @override
  String get fontStroke => '字型描邊';

  @override
  String get showColor => '顯示顏色';

  @override
  String get massiveMode => '密集模式';

  @override
  String get danmakuSpeedTitle => '彈幕速度';

  @override
  String danmakuSpeed(Object percent) {
    return '速度：$percent%';
  }

  @override
  String get opacity => '透明度';

  @override
  String get fontSize => '字型大小';

  @override
  String get fontWeight => '字型粗幼';

  @override
  String get displayArea => '顯示區域';

  @override
  String get logoutSuccess => '已登出';

  @override
  String get openAuthorizationFailed => '開啟授權頁面失敗';

  @override
  String get loginStateLoadFailed => '載入登入狀態失敗';

  @override
  String get notLoggedIn => '尚未登入';

  @override
  String get loginToManageAccount => '登入後可管理帳戶資訊、綁定 Bangumi 帳戶';

  @override
  String get login => '登入';

  @override
  String get error => '錯誤';

  @override
  String get moreActions => '更多操作';

  @override
  String get unableOpenLink => '無法開啟連結';

  @override
  String get websiteLinkCopied => '網站連結已複製到剪貼簿';

  @override
  String saveImageFailed(Object error) {
    return '儲存圖片失敗: $error';
  }

  @override
  String get openInBrowser => '在瀏覽器中查看';

  @override
  String get downloadCover => '下載封面';

  @override
  String get copyWebsite => '複製網站連結';

  @override
  String get loginSuccess => '登入成功';

  @override
  String get welcomeTo => '歡迎來到 ';

  @override
  String get loginToManageCollection => '登入後管理收藏';

  @override
  String get email => '電子郵件';

  @override
  String get password => '密碼';

  @override
  String get enterEmail => '請輸入電子郵件';

  @override
  String get invalidEmail => '請輸入有效的電子郵件';

  @override
  String get enterPassword => '請輸入密碼';

  @override
  String get passwordMinLength => '密碼至少需要 6 位';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get forgotPassword => '忘記密碼';

  @override
  String get loggingIn => '登入中...';

  @override
  String get bangumiAuthorizeLogin => 'Bangumi 授權登入';

  @override
  String get bangumi => 'Bangumi';

  @override
  String get noAccount => '還沒有帳號？';

  @override
  String get registerNow => '立即註冊';

  @override
  String get authorizeLogin => '授權登入';

  @override
  String get registerAccount => '註冊帳戶';

  @override
  String get registerSuccess => '註冊成功';

  @override
  String get registerTitle => '註冊';

  @override
  String get createAccount => '建立帳號';

  @override
  String get registerSubtitle => '加入 AnimeFlow，同步你的追番體驗';

  @override
  String get enterGraphicCaptcha => '請先填寫圖形驗證碼';

  @override
  String get emailCodeSent => '驗證碼已寄出，請查收電子郵件';

  @override
  String get invalidEmailFormat => '電子郵件格式不正確';

  @override
  String get confirmPassword => '確認密碼';

  @override
  String get passwordLengthRange => '密碼長度需在 6-30 位之間';

  @override
  String get enterConfirmPassword => '請再次輸入密碼';

  @override
  String get passwordMismatch => '兩次輸入的密碼不一致';

  @override
  String get emailVerificationCode => '電子郵件驗證碼';

  @override
  String get enterEmailCode => '請輸入電子郵件驗證碼';

  @override
  String get emailCodeLength => '驗證碼必須為 6 位數字';

  @override
  String get haveAccountBackToLogin => '已有帳號？返回登入';

  @override
  String get accountInfo => '帳戶資訊';

  @override
  String get thirdPartyAccounts => '第三方帳戶';

  @override
  String get accountActions => '帳戶操作';

  @override
  String get nicknameUpdated => '暱稱已更新';

  @override
  String get waitingBangumiAuthorization => '正在等待 Bangumi 授權結果...';

  @override
  String get authorizing => '授權中...';

  @override
  String get bound => '已綁定';

  @override
  String get unbound => '未綁定';

  @override
  String get loading => '載入中...';

  @override
  String get bindStatusLoadFailed => '取得綁定狀態失敗';

  @override
  String get bindBangumiHint => '綁定 Bangumi 後可雙向同步收藏資料';

  @override
  String get bindBangumiAccount => '綁定 Bangumi 帳戶';

  @override
  String get confirmUnbind => '確認解除綁定';

  @override
  String get unbindConfirmation => '確定要解除綁定 Bangumi 帳戶嗎？解除後可能影響部分功能。';

  @override
  String get confirmUnbindAction => '確定解除綁定';

  @override
  String get unbind => '解除綁定';

  @override
  String get bangumiBindSuccessHint => 'Bangumi 授權與綁定應可正常使用。';

  @override
  String get bangumiBindFailureHint => '授權或綁定 Bangumi 時，建議開啟 VPN 或 Proxy 後再試。';

  @override
  String version(Object version) {
    return '版本 $version';
  }

  @override
  String get autoUpdate => '自動更新';

  @override
  String get openSource => '開源地址';

  @override
  String get unableOpenWeb => '無法開啟網頁';

  @override
  String get deviceUnsupportedWeb => '你的裝置可能不支援此功能';

  @override
  String get thanks => '鳴謝';

  @override
  String get privacyPolicy => '私隱政策';

  @override
  String get specialThanks => '特別鳴謝';

  @override
  String get thanksDescription => '感謝以下優秀的開源專案和技術支援，讓 AnimeFlow 變得更好';

  @override
  String get kazumiWebViewSupport => 'Kazumi 專案提供的 WebView 技術支援';

  @override
  String get mediaKitDescription => '跨平台影片播放器，支援高品質影片播放';

  @override
  String get echHttpDescription => '提供 ECH 支援，改善圖片載入體驗';

  @override
  String get canvasDanmakuDescription => '彈幕插件，提供流暢的彈幕繪製';

  @override
  String get dandanplayDescription => '提供豐富的彈幕資料來源';

  @override
  String get bangumiDescription => '提供番劇資訊和使用者資料同步服務';

  @override
  String get anime4kDescription => '超解析度技術，提升影片畫質';

  @override
  String get traceMoeDescription => '提供以圖識別番劇功能';

  @override
  String get sponsor => '贊助';

  @override
  String get sponsorHeroTitle => '支持 AnimeFlow';

  @override
  String get sponsorHeroDescription =>
      'AnimeFlow 始終堅持免費、開源、無廣告。你的每一份支持，都會用於伺服器與頻寬開銷、持續開發與維護，讓這個專案走得更遠。';

  @override
  String get sponsorReasonsTitle => '你的支持用在哪裡';

  @override
  String get sponsorReasonsDescription =>
      '伺服器與頻寬：番劇資料、外掛與版本更新都依賴伺服器與 CDN，贊助用於分擔這些持續開銷。\n持續開發與維護：修復問題、適配新平台，打磨播放器、彈幕與外掛體驗。\n保持純粹：拒絕開屏廣告、不販售使用者資料，贊助是讓專案健康運轉的最好方式。';

  @override
  String get sponsorMethodsTitle => '贊助方式';

  @override
  String get sponsorAfdian => '愛發電';

  @override
  String get sponsorAfdianDescription => '適合長期支持，可按月贊助，也能留下你的暱稱。';

  @override
  String get sponsorAlipay => '支付寶';

  @override
  String get sponsorAlipayDescription => '掃碼或轉帳，一次性支持，方便快速。';

  @override
  String get sponsorWechat => '微信讚賞';

  @override
  String get sponsorWechatDescription => '掃碼讚賞，金額隨心。';

  @override
  String get sponsorGithub => 'GitHub Sponsors';

  @override
  String get sponsorGithubDescription => '面向開發者，支持按月贊助並展示在個人主頁。';

  @override
  String get sponsorUnavailable => '該贊助管道即將開放，敬請期待';

  @override
  String get sponsorFooterTitle => '感謝每一份支持';

  @override
  String get sponsorFooterDescription => '無論金額多少，都謝謝你願意支持 AnimeFlow ❤️ 點個 Star、幫忙宣傳或回報問題，同樣是最好的支持。';

  @override
  String fontRefreshFailed(Object error) {
    return '重新整理失敗：$error';
  }

  @override
  String get refreshFontList => '重新整理字型列表';

  @override
  String get localFonts => '本機字型';

  @override
  String get importFont => '匯入字型';

  @override
  String fontFormats(int limit) {
    return '支援 TTF、OTF 和 TTC 檔案，單一檔案最大 $limit MiB';
  }

  @override
  String fontTooLarge(int limit) {
    return '字型檔案不能超過 $limit MiB';
  }

  @override
  String get fontImported => '字型已匯入';

  @override
  String get invalidFontFile => '請選擇有效的 TTF、OTF 或 TTC 字型檔案';

  @override
  String get fontImportFailed => '匯入失敗，請檢查檔案是否可讀及儲存空間是否足夠';

  @override
  String get fontLibrary => '字型庫';

  @override
  String get currentFont => '目前字型';

  @override
  String get currentFontPreview => '目前效果';

  @override
  String get onlineFonts => '線上字型';

  @override
  String get noDownloadedFonts => '尚未下載任何字型';

  @override
  String get applyFontAction => '套用';

  @override
  String get fontMirrorLabel => '字型下載線路';

  @override
  String get fontMirrorSubtitle => '用於字型列表、預覽與下載';

  @override
  String get fontDelayHint => '新上架的字型可能會延遲顯示';

  @override
  String get fontRestartHint => '如果字型效果沒有完整顯示，請重新啟動應用程式';

  @override
  String get noOtherFonts => '暫無其他可用字型';

  @override
  String get downloadedOrphanFonts => '本機已下載（遠端已下架）';

  @override
  String get orphanFontDescription => '以下字型不再出現在遠端儲存庫，但本機仍保留字型檔案。可在此處直接刪除或繼續套用。';

  @override
  String get fontListLoadFailed => '載入字型列表失敗';

  @override
  String get systemFontSubtitle => '使用系統預設字型';

  @override
  String fontAuthorInfo(Object author, Object size) {
    return '$author · $size';
  }

  @override
  String get downloadFont => '下載字型';

  @override
  String get appliedFont => '已套用，點擊取消使用';

  @override
  String get applyFont => '點擊套用此字型';

  @override
  String get deleteDownloadedFont => '刪除已下載字型';

  @override
  String get downloadFontFailedRetry => '下載失敗，點擊重試';

  @override
  String get deleteFont => '刪除字型';

  @override
  String deleteSelectedFontConfirmation(Object fontName) {
    return '將刪除「$fontName」的本機檔案，並恢復為系統字型，確定繼續？';
  }

  @override
  String deleteFontConfirmation(Object fontName) {
    return '確定刪除「$fontName」的本機字型檔案？';
  }

  @override
  String get previewLoadFailed => '預覽載入失敗';

  @override
  String get fontPreviewHeadline => '歡迎使用 AnimeFlow';

  @override
  String get orphanFontAvailable => '遠端儲存庫已下架，仍可繼續使用本機字型';

  @override
  String get orphanFontMissing => '本機字型檔案已遺失，可在此處清理記錄';

  @override
  String get confirmDelete => '確認刪除';

  @override
  String deleteSourceConfirmation(Object name) {
    return '確定要刪除資料來源 \"$name\" 嗎？此操作不可恢復。';
  }

  @override
  String get deleteSuccess => '刪除成功';

  @override
  String get deleteFailed => '刪除失敗';

  @override
  String sourceDeleted(Object name) {
    return '資料來源 \"$name\" 已被刪除';
  }

  @override
  String sourceDeleteFailed(Object error, Object name) {
    return '刪除資料來源 \"$name\" 時發生錯誤：$error';
  }

  @override
  String get downloadConfig => '下載設定';

  @override
  String get addSource => '新增資料來源';

  @override
  String get editSource => '編輯資料來源';

  @override
  String get saveFailed => '儲存失敗';

  @override
  String dataSaveFailed(Object error) {
    return '資料儲存失敗：$error';
  }

  @override
  String get fieldRequired => '此欄位不能為空';

  @override
  String get versionNumber => '版本號';

  @override
  String get versionExample => '例如（1.0.0）';

  @override
  String get sourceName => '名稱';

  @override
  String get sourceNameHint => '網站名稱，請使用唯一值以避免覆蓋其他設定。';

  @override
  String get iconLink => '圖示連結';

  @override
  String get websiteLink => '網站連結';

  @override
  String get websiteLinkHint => '網站主連結，避免以 / 結尾。';

  @override
  String get searchLink => '搜尋連結';

  @override
  String searchLinkHint(Object keyword) {
    return '使用 $keyword 搜尋關鍵字，例如：https://dm.xifanacg.com/search.html?wd=$keyword';
  }

  @override
  String get searchContentList => '搜尋內容列表';

  @override
  String get searchListName => '搜尋列表名稱';

  @override
  String get searchListLink => '搜尋列表連結';

  @override
  String get lineName => '線路名稱';

  @override
  String get episodeList => '劇集列表';

  @override
  String get episode => '劇集';

  @override
  String get episodeHint => '從劇集列表資料中取得劇集連結的 XPath';

  @override
  String get antiCrawlerOptional => '反爬蟲／驗證碼（可選）';

  @override
  String get enableWebViewCaptcha => '啟用 WebView 驗證碼處理';

  @override
  String get webViewCaptchaSubtitle => '搜尋觸發驗證碼時，使用 WebView 完成驗證並儲存 Cookie';

  @override
  String get captchaType => '驗證類型';

  @override
  String get imageCaptchaManual => '圖片驗證碼（手動輸入）';

  @override
  String get autoClickCaptcha => '自動點擊驗證按鈕';

  @override
  String get captchaImageXPath => '驗證碼圖片 XPath';

  @override
  String get captchaImageXPathHint => '在 WebView 中定位驗證碼圖片元素';

  @override
  String get captchaInputXPath => '驗證碼輸入框 XPath';

  @override
  String get captchaInputXPathHint => '供使用者在 WebView 中輸入驗證碼的 input 元素';

  @override
  String get submitCaptchaXPath => '提交驗證碼按鈕 XPath';

  @override
  String get verifyButtonXPath => '驗證按鈕 XPath';

  @override
  String get submitCaptchaHint => '輸入驗證碼後要點擊的按鈕';

  @override
  String get autoClickCaptchaHint => '偵測到後自動點擊的驗證按鈕（例如「我不是機器人」）';

  @override
  String get downloadSuccess => '下載成功';

  @override
  String pluginDownloaded(Object name) {
    return '外掛 \"$name\" 已下載';
  }

  @override
  String pluginDownloadFailed(Object name, Object error) {
    return '下載外掛 \"$name\" 時發生錯誤：$error';
  }

  @override
  String get updateSuccess => '更新成功';

  @override
  String pluginUpdated(Object name, Object version) {
    return '外掛 \"$name\" 已更新至版本 $version';
  }

  @override
  String pluginUpdateFailed(Object name, Object error) {
    return '更新外掛 \"$name\" 時發生錯誤：$error';
  }

  @override
  String get sharePlugin => '分享外掛';

  @override
  String get importPlugin => '匯入外掛';

  @override
  String pluginShareFailed(Object name, Object error) {
    return '分享外掛 \"$name\" 失敗：$error';
  }

  @override
  String pluginImported(Object name) {
    return '外掛 \"$name\" 已匯入';
  }

  @override
  String pluginImportFailed(Object error) {
    return '匯入外掛失敗：$error';
  }

  @override
  String get copyPlugin => '複製外掛';

  @override
  String get importPluginFile => '從 JSON 檔案匯入外掛';

  @override
  String get pastePlugin => '從剪貼簿匯入外掛';

  @override
  String pluginCopied(Object name) {
    return '外掛 \"$name\" 已複製到剪貼簿';
  }

  @override
  String pluginCopyFailed(Object name, Object error) {
    return '複製外掛 \"$name\" 失敗：$error';
  }

  @override
  String get downloadSources => '下載資料來源';

  @override
  String get downloadSourcesSubtitle => '目前會從 GitHub 儲存庫下載資料來源，請注意網絡環境，下拉刷新資料';

  @override
  String get useMirror => '使用鏡像';

  @override
  String get useMirrorSubtitle => '無法直接連接 GitHub 時開啟，通過鏡像取得外掛列表';

  @override
  String get noDataRefresh => '找不到資料，請刷新';

  @override
  String get downloaded => '已下載';

  @override
  String get updating => '更新中…';

  @override
  String get update => '更新';

  @override
  String pluginVersionDate(Object version, Object date) {
    return '版本：$version - $date';
  }

  @override
  String get collectionSyncTitle => '收藏同步';

  @override
  String get collectionSyncDescription => '綁定後，AnimeFlow 與 Bangumi 的收藏會雙向同步';

  @override
  String get collectionSyncHint => '當你發現 Bangumi 與 AnimeFlow 收藏不同步時，可以點擊「同步 Bangumi 收藏」進行雙向同步';

  @override
  String get collectionSyncStarted => '收藏同步已開始';

  @override
  String get syncStartFailed => '啟動同步失敗';

  @override
  String get refreshStatus => '重新整理狀態';

  @override
  String get refreshStatusFailed => '重新整理狀態失敗';

  @override
  String syncedItems(Object count) {
    return '已同步 $count 條';
  }

  @override
  String get syncInProgress => '同步進行中…';

  @override
  String get manualSync => '手動同步';

  @override
  String get syncBangumiCollection => '同步收藏';

  @override
  String get syncStatusLoadFailed => '取得同步狀態失敗';

  @override
  String get syncStatusIdle => '未同步';

  @override
  String get syncStatusRunning => '同步中';

  @override
  String get syncStatusSuccess => '同步完成';

  @override
  String get syncStatusFailed => '同步失敗';

  @override
  String get introduction => '簡介';

  @override
  String get collection => '收藏';

  @override
  String get timeline => '時間軸';

  @override
  String get userInfoUnavailable => '無法取得使用者資訊';

  @override
  String get timelineComingSoon => '時間軸功能即將推出';

  @override
  String get statistics => '統計';

  @override
  String get bio => '個人簡介';

  @override
  String get location => '所在地';

  @override
  String get website => '網站';

  @override
  String get mysteriousUser => '這位使用者很神秘';

  @override
  String get manualSearchResource => '手動搜尋資源';

  @override
  String get searchByAlias => '使用別名搜尋';

  @override
  String get restoreDefaultSearchKeyword => '恢復預設關鍵字';

  @override
  String fetchingResource(Object website) {
    return '正在取得 $website 的資源';
  }

  @override
  String get reSearchingResource => '目前網站正在重新搜尋，請稍候片刻。';

  @override
  String resourceRequestFailed(Object website) {
    return '$website 請求失敗';
  }

  @override
  String resourceNotFoundForSite(Object website) {
    return '$website 暫未搜尋到資源';
  }

  @override
  String get noPlayableSourceHint => '沒有搜尋到可用播放來源。你可以稍後重試，或切換其他網站。';

  @override
  String get searchAgain => '重新搜尋';

  @override
  String get unnamedLine => '未命名線路';

  @override
  String get descending => '降冪';

  @override
  String get ascending => '升冪';

  @override
  String get lineFilter => '線路篩選';

  @override
  String get allLines => '全部線路';

  @override
  String currentEpisodeCount(Object count) {
    return '目前集數($count)';
  }

  @override
  String allEpisodesCount(Object count) {
    return '全集($count)';
  }

  @override
  String get noPlayableSourceForEpisode => '目前劇集沒有可用播放來源';

  @override
  String get episodeNotInResultsHint => '目前選取的劇集不在這些結果中。你可以切換到「全部集數」手動指定資源網站集數。';

  @override
  String get episodeNoSourceHint => '目前劇集沒有找到相符的播放來源。';

  @override
  String get noSelectableEpisodes => '沒有可選集數';

  @override
  String get siteNoEpisodes => '目前網站沒有回傳可用播放集數。';

  @override
  String videoSourceLoadFailed(Object error) {
    return '取得影片來源失敗：$error';
  }

  @override
  String get matchLabel => '相符度：';

  @override
  String get verificationSuccess => '驗證成功';

  @override
  String get verificationRetrying => '正在重新搜尋，請稍候…';

  @override
  String get enterCaptcha => '請輸入驗證碼';

  @override
  String get captchaMayBeWrong => '驗證碼可能有誤，請重新輸入';

  @override
  String siteRequiresCaptcha(Object website) {
    return '$website 需要驗證碼驗證';
  }

  @override
  String get verify => '進行驗證';

  @override
  String siteAutoVerifying(Object website) {
    return '$website 正在自動完成驗證，請稍候';
  }

  @override
  String captchaVerification(Object website) {
    return '$website 驗證碼驗證';
  }

  @override
  String get loadingCaptchaImage => '正在載入驗證碼圖片…';

  @override
  String get imageDecodeFailed => '圖片解碼失敗';

  @override
  String episodeNumber(Object episode) {
    return '第$episode集';
  }

  @override
  String watchedLabel(Object progress) {
    return '觀看$progress';
  }

  @override
  String playEpisode(Object episode) {
    return '$episode';
  }

  @override
  String get downloadsTitle => '下載管理';

  @override
  String get downloadTasksEmpty => '暫無下載任務';

  @override
  String get downloadSelectionTitle => '下載選集';

  @override
  String get downloadResources => '下載資源';

  @override
  String get downloadSettings => '下載設定';

  @override
  String get downloadLocation => '資源下載位置';

  @override
  String get downloadLocationUnavailable => '無法取得下載位置';

  @override
  String get downloadLocationSelect => '選擇下載位置';

  @override
  String get downloadLocationUnsupported => '目前裝置不支援自訂下載位置';

  @override
  String get downloadLocationPermissionDenied => '請授予儲存空間存取權限後再修改下載位置';

  @override
  String get downloadLocationNotWritable => '無法寫入所選目錄，請選擇其他下載位置';

  @override
  String get downloadLocationSelectFailed => '修改下載位置失敗，請重試';

  @override
  String get downloadDirectoryAccessLost => '下載目錄存取權限已失效，請在下載設定中重新選擇目錄並授予權限';

  @override
  String get downloadDirectoryWriteFailed => '下載目錄無法使用或寫入，請檢查儲存裝置、剩餘空間和寫入權限，或在下載設定中重新選擇目錄';

  @override
  String get downloadDanmaku => '同時下載彈幕';

  @override
  String get downloadDanmakuDescription => '下載完成後保存本地彈幕，失敗不影響影片';

  @override
  String get downloadParallelEpisodes => '同時下載劇集數';

  @override
  String get downloadParallelEpisodesDescription => '同時下載的劇集數量';

  @override
  String get downloadParallelSegments => '分片並發數';

  @override
  String get downloadParallelSegmentsDescription => '單集同時下載的影片分片數量';

  @override
  String get downloadWithDanmaku => '含彈幕';

  @override
  String get downloadWithoutDanmaku => '無彈幕';

  @override
  String get expandDownloadEpisodes => '展開劇集';

  @override
  String get collapseDownloadEpisodes => '收起劇集';

  @override
  String selectedEpisodesCount(Object count) {
    return '已選 $count 集';
  }

  @override
  String get startDownload => '開始下載';

  @override
  String get resumeDownload => '繼續下載';

  @override
  String get deleteDownloadTask => '刪除下載任務';

  @override
  String deleteDownloadTaskConfirmation(Object episode) {
    return '確定刪除「$episode」的下載資源嗎？';
  }

  @override
  String downloadTaskProgress(Object completed, Object total) {
    return '已完成 $completed/$total';
  }

  @override
  String get queued => '排隊中';

  @override
  String get downloadResolving => '解析中';

  @override
  String get downloadDownloadingStatus => '下載中';

  @override
  String get downloadCompletedStatus => '已完成';

  @override
  String get downloadFailedStatus => '已失敗';

  @override
  String get resetPassword => '重設密碼';

  @override
  String get newPassword => '新密碼';

  @override
  String get backToLogin => '返回登入';

  @override
  String get resetPasswordDescription => '透過電子郵件驗證碼重設登入密碼，每個電子郵件每天只能重設一次';

  @override
  String get passwordResetSuccess => '密碼重設成功，請使用新密碼登入';

  @override
  String get enterNewPassword => '請輸入新密碼';

  @override
  String get confirmNewPassword => '確認新密碼';

  @override
  String get enterConfirmNewPassword => '請再次輸入新密碼';

  @override
  String get sendEmailCode => '傳送驗證碼';

  @override
  String get enterGraphicCaptchaCode => '輸入6位驗證碼';

  @override
  String get downloadNotificationTitle => 'AnimeFlow 下載';

  @override
  String downloadNotificationStatus(Object active, Object completed, Object total, Object speed) {
    return '正在下載 $active 個任務 · 已完成 $completed/$total · $speed';
  }

  @override
  String get downloadPauseAll => '暫停全部';

  @override
  String downloadSizeProgress(Object downloaded, Object total) {
    return '$downloaded / $total';
  }

  @override
  String get playerKernel => '播放器內核';

  @override
  String get selectPlayerKernel => '選擇播放器內核';

  @override
  String get playerKernelTroubleshootingHint => '播放頁無法播放或發生閃退時，可嘗試切換播放器內核';

  @override
  String get playerKernelSwitchFailed => '播放器內核切換失敗';

  @override
  String get playerKernelMpv => 'Mpv';

  @override
  String get playerKernelMdk => 'MDK';

  @override
  String get hardwareDecoding => '硬件解碼';

  @override
  String get hardwareDecodingHint => '優先使用硬件解碼；切換後會重新載入目前影片。';

  @override
  String get hardwareDecodingFailed => '切換解碼模式失敗';

  @override
  String get danmakuWaitingForVideo => '等待影片載入完畢...';

  @override
  String get danmakuLoading => '彈幕載入中…';

  @override
  String get danmakuSwitching => '正在切換彈幕…';

  @override
  String get collectionSaved => '收藏已儲存';

  @override
  String get collectionSavedLocally => '收藏已儲存，尚未同步到 Bangumi';

  @override
  String get collectionSavedPending => '收藏已儲存，等待同步到 Bangumi，伺服器將自動重試';

  @override
  String get collectionSavedAuthRequired => '收藏已儲存，但尚未同步到 Bangumi；請重新授權後再試';

  @override
  String get collectionSavedConflict => '收藏已儲存，但與 Bangumi 資料存在衝突，自動同步已暫停';

  @override
  String get collectionSavedSynced => '收藏已儲存並同步到 Bangumi';

  @override
  String get collectionSelectType => '請選擇收藏分類';

  @override
  String get syncConflictsTitle => '處理收藏分類衝突';

  @override
  String syncPendingSummary(int conflicts, int failed) {
    return '收藏同步：$conflicts 條衝突，$failed 條失敗';
  }

  @override
  String syncConflictSides(String local, String remote) {
    return 'AnimeFlow：$local · Bangumi：$remote';
  }

  @override
  String get syncUseLocal => '已載入項目採用 AnimeFlow';

  @override
  String get syncUseRemote => '已載入項目採用 Bangumi';

  @override
  String syncSubmitSelected(int count) {
    return '提交已選 $count 項';
  }

  @override
  String get syncLoadMore => '載入更多衝突';

  @override
  String get syncNoConflicts => '目前沒有待選擇的衝突';

  @override
  String get syncAccepted => '選擇已接收，背景正在處理。可關閉此視窗，稍後查看結果。';

  @override
  String get syncResolveFailed => '部分選擇可能已接收。請重新整理核對；變更的項目需重新選擇。';

  @override
  String get syncRefreshRequired => '重新整理後繼續處理';

  @override
  String get syncWaitingConflict => '等待處理衝突';

  @override
  String get syncPartialFailed => '部分失敗';

  @override
  String get syncCancelled => '已取消';

  @override
  String get syncUnknown => '未知狀態，請重新整理';

  @override
  String get syncRetryMessage => '同步暫時失敗，伺服器會自動重試。恢復後繼續檢查衝突。';

  @override
  String get syncBindingChanged => '帳號或 Bangumi 綁定已變更，請關閉後重新開啟。';

  @override
  String get syncOpenConflicts => '處理衝突';

  @override
  String syncSubject(int id) {
    return '項目 $id';
  }

  @override
  String get sectionBasic => '基礎資訊';

  @override
  String get sectionSearch => '搜尋設定';

  @override
  String get sectionChapter => '劇集設定';

  @override
  String get searchModeLabel => '搜尋模式';

  @override
  String get chapterModeLabel => '劇集模式';

  @override
  String get requestMethod => '請求方法';

  @override
  String get requestUrl => '請求網址';

  @override
  String get requestHeaders => '請求標頭（JSON）';

  @override
  String get requestQuery => '查詢參數（JSON）';

  @override
  String get requestBodyType => '請求主體類型';

  @override
  String get requestBody => '請求主體（JSON）';

  @override
  String get bodyTypeNone => '無';

  @override
  String get bodyTypeJson => 'JSON';

  @override
  String get bodyTypeForm => '表單';

  @override
  String get apiListPath => '搜尋結果列表 JSONPath';

  @override
  String get apiNamePath => '名稱 JSONPath';

  @override
  String get apiSourcePath => '連結 JSONPath';

  @override
  String get chapterFormat => '回應格式';

  @override
  String get chapterFormatNested => '嵌套結構';

  @override
  String get chapterFormatDelimited => '分隔符字串';

  @override
  String get apiRoadsPath => '線路列表 JSONPath';

  @override
  String get apiRoadNamePath => '線路名稱 JSONPath';

  @override
  String get apiEpisodesPath => '劇集列表 JSONPath';

  @override
  String get apiEpisodeNamePath => '劇集名稱 JSONPath';

  @override
  String get apiEpisodeUrlPath => '劇集網址 JSONPath';

  @override
  String get apiRoadNamesPath => '線路名稱欄位 JSONPath';

  @override
  String get apiRoadEpisodesPath => '劇集內容欄位 JSONPath';

  @override
  String get apiRoadSeparator => '線路分隔符';

  @override
  String get apiEpisodeSeparator => '劇集分隔符';

  @override
  String get apiFieldSeparator => '欄位分隔符';

  @override
  String get sectionPlayback => '播放設定';

  @override
  String get playbackModeLabel => '播放模式';

  @override
  String get playbackUrlPath => '播放網址 JSONPath';

  @override
  String get playbackRoadVariables => '線路變數（JSON）';

  @override
  String get playbackEpisodeVariables => '劇集變數（JSON）';

  @override
  String get apiVariables => '變數（JSON）';

  @override
  String get apiEpisodePage => '啟用播放頁模板';

  @override
  String get apiEpisodePageUrl => '播放頁網址模板';

  @override
  String get apiEpisodePageQuery => '播放頁查詢參數（JSON）';

  @override
  String get captchaDetectType => '驗證頁偵測方式';

  @override
  String get captchaDetectValue => '驗證頁偵測內容';

  @override
  String get captchaPageUrl => '驗證頁網址';

  @override
  String get captchaDetectText => '文字';

  @override
  String get captchaDetectRegex => '正規表達式';

  @override
  String get invalidJsonFormat => 'JSON 格式不正確';

  @override
  String pluginRequiresNewerClient(Object name) {
    return '外掛 \"$name\" 需要更新 AnimeFlow 後才能使用';
  }

  @override
  String get pluginNeedsNewerClient => '需要更新用戶端';

  @override
  String get voiceActorsTitle => '聲優';

  @override
  String get noVoiceActors => '暫無聲優資訊';

  @override
  String voiceActorCareers(String careers) {
    return '職業：$careers';
  }

  @override
  String get voiceActorCareerSeiyu => '聲優';

  @override
  String get voiceActorCareerActor => '演員';

  @override
  String get voiceActorCareerArtist => '藝人';

  @override
  String get clearImageCache => '清除圖片快取';

  @override
  String get clearImageCacheTitle => '清除圖片快取？';

  @override
  String get clearImageCacheDescription => '圖片會在下次載入時重新下載。影片、紀錄和設定不會刪除。';

  @override
  String get imageCacheCalculating => '正在統計…';

  @override
  String get imageCacheClearing => '正在清除…';

  @override
  String get imageCacheSizeFailed => '統計失敗，請重試';

  @override
  String get imageCacheCleared => '圖片快取已清除';

  @override
  String get imageCacheClearFailed => '清除失敗，請稍後重試';

  @override
  String get popularAnimeUpdateAvailable => '熱門動畫有更新，點擊重新整理';

  @override
  String get cacheUsageTitle => '快取總大小';

  @override
  String get imageCacheLabel => '圖片';

  @override
  String get animeInfoCacheLabel => '條目詳情';

  @override
  String get userDataCacheLabel => '用戶資料';

  @override
  String get cacheSelectAll => '全選';

  @override
  String get cacheDeselectAll => '取消全選';

  @override
  String get cacheSelectedSize => '已選快取';

  @override
  String get clearSelectedCache => '清除所選';

  @override
  String get clearSelectedCacheTitle => '清除所選快取？';

  @override
  String get clearSelectedCacheDescription => '快取會在下次使用時重新載入。下載的影片、觀看紀錄和設定會保留。';

  @override
  String get selectedCacheCleared => '所選快取已清除';

  @override
  String get selectedCacheClearFailed => '部分快取清除失敗，請重試';

  @override
  String get rulesMirrorLabel => '規則下載線路';

  @override
  String get rulesMirrorSubtitle => '用於規則列表、下載與更新';

  @override
  String get updateDownloadRoute => '下載線路';

  @override
  String get updateDownloadRouteHint => '您可以在下方選擇下載線路';

  @override
  String get updatesHeroTitle => '每一次更新，\n都讓體驗更進一步。';

  @override
  String get updatesHeroSubtitle => '查看 AnimeFlow 的版本記錄與改進';

  @override
  String get latest => '最新';

  @override
  String get updatesHistory => '歷史版本';

  @override
  String get updatesScrollHint => '向下捲動查看更多';

  @override
  String get updatesErrorTitle => '暫時無法取得更新';

  @override
  String get updatesErrorHint => '請檢查網絡連線，然後重試';

  @override
  String get updatesEmptyTitle => '還沒有更新記錄';

  @override
  String get updatesEmptyHint => '有新版本時，更新資訊會顯示在這裡';

  @override
  String get updatesNoNotes => '暫無更新說明';

  @override
  String get updatesViewGithub => '查看 GitHub 版本';

  @override
  String get introWelcome => '今天，追哪部？';

  @override
  String get introAbout => '在 AnimeFlow 看每週新番，收藏想看的作品。下次開啟，從上次停下的地方接著看。';

  @override
  String get introStationWelcome => '歡迎';

  @override
  String get introStationSources => '播放來源';

  @override
  String get introStationAccount => '帳號';

  @override
  String get introWatchlist => '收藏清單';

  @override
  String get introResume => '繼續觀看';

  @override
  String get introScheduleHint => '按播出日期，看看今天有哪些新番更新。';

  @override
  String get introWatchlistHint => '遇到想看的作品，先收進清單。';

  @override
  String get introResumeHint => '再次開啟劇集，從上次停下的地方繼續。';

  @override
  String get introStart => '開始使用';

  @override
  String get introRules => '選幾個常看的網站';

  @override
  String get introRulesBody => '下載對應規則後，就能從這些網站尋找集數。也可以稍後在設定中新增。';

  @override
  String get introNoRules => '尚未下載規則';

  @override
  String get introNoRulesBody => '至少需要一條規則才能搜尋可播放的集數。你也可以稍後到設定中新增規則。';

  @override
  String get introRulesLater => '稍後下載';

  @override
  String get introChooseRules => '返回選擇';

  @override
  String get introNext => '下一步';

  @override
  String get introAccount => '帶上你的追番清單';

  @override
  String get introAccountBody => '登入後可以在不同裝置上同步收藏。想先看看？訪客也能直接看動畫。';

  @override
  String get introGuest => '以訪客身分進入';
}

/// The translations for Chinese, as used in Taiwan, using the Han script (`zh_Hant_TW`).
class AppLocalizationsZhHantTw extends AppLocalizationsZh {
  AppLocalizationsZhHantTw() : super('zh_Hant_TW');

  @override
  String get introExit => '退出';

  @override
  String get upscaleTitle => '超解析度';

  @override
  String get upscaleLightweight => '輕量檔';

  @override
  String get upscaleEfficiency => '效率檔';

  @override
  String get upscaleQuality => '品質檔';

  @override
  String get upscaleLowPower => '低功耗';

  @override
  String get pressBackAgainToExit => '再按一次返回鍵退出應用程式';

  @override
  String get defaultCollectionCategory => '預設收藏分類';

  @override
  String get defaultCollectionCategoryDescription => '選擇開啟我的收藏時顯示的分類。';

  @override
  String get pageSettings => '頁面設定';

  @override
  String get startupPage => '啟動預設頁面';

  @override
  String get startupPageDescription => '選擇應用程式啟動時預設顯示的頁面，下次啟動時生效。';

  @override
  String get wallpaperImageSize => '圖片尺寸';

  @override
  String get wallpaperBackdrop => '橫向劇照';

  @override
  String get wallpaperPoster => '直向海報';

  @override
  String wallpaperImageCount(int count) {
    return '共 $count 張圖片';
  }

  @override
  String get favoriteWallpapers => '收藏桌布';

  @override
  String get favoriteWallpapersSubtitle => '把喜歡的畫面，留在這裡。';

  @override
  String favoriteWallpapersCount(int count) {
    return '$count 個番劇';
  }

  @override
  String get favoriteWallpapersEmpty => '還沒有收藏的桌布';

  @override
  String favoriteWallpapersRemoveConfirm(String name) {
    return '確定取消收藏「$name」嗎？';
  }

  @override
  String get favoriteWallpapersEmptyHint => '在桌布詳情中收藏喜歡的畫面';

  @override
  String get favoriteWallpapersExplore => '去探索';

  @override
  String get favoriteWallpapersLoadMore => '載入更多';

  @override
  String get wallpaperDownload => '下載桌布';

  @override
  String get wallpaperShare => '分享';

  @override
  String get wallpaperCopyLink => '複製連結';

  @override
  String get wallpaperMore => '更多桌布';

  @override
  String get wallpaperViewAnime => '查看動畫';

  @override
  String get wallpaperPrevious => '上一張';

  @override
  String get wallpaperNext => '下一張';

  @override
  String wallpaperThumbnail(int index) {
    return '第 $index 張圖片';
  }

  @override
  String get wallpaperActionFailed => '操作失敗，請重試';

  @override
  String get wallpapers => '桌布';

  @override
  String get changePassword => '修改密碼';

  @override
  String get oldPassword => '舊密碼';

  @override
  String get enterOldPassword => '請輸入舊密碼';

  @override
  String get changePasswordDescription => '修改成功後，所有裝置的登入工作階段都會失效，請使用新密碼重新登入。';

  @override
  String get passwordChangeSuccess => '密碼修改成功，請使用新密碼重新登入';

  @override
  String get passwordChangeFailed => '修改密碼失敗，請重試';

  @override
  String get generalSettingsTitle => '一般設定';

  @override
  String get languageLabel => '語言';

  @override
  String get echImageLoading => 'ECH 圖片載入優化';

  @override
  String get echImageLoadingDescription => '透過 ECH 存取已設定網域的圖片';

  @override
  String get echImageRoute => 'ECH 圖片連線';

  @override
  String get echImageRouteHint => '新增需要透過 ECH 存取的圖片網域。每個網域可分別設定固定 IP，留空時使用 DNS 解析。網域須發布可用的 ECH 設定。';

  @override
  String get echImageAddHost => '新增網域';

  @override
  String get echImageDuplicateHost => '網域不能重複';

  @override
  String get echImageHost => '圖片網域';

  @override
  String get echImageFixedIp => '固定 IP';

  @override
  String get echImageAddIp => '新增 IP';

  @override
  String get echImageSave => '儲存';

  @override
  String get echImageRestoreDefaults => '還原預設值';

  @override
  String get echImageRestartRequired => '變更將在重新啟動應用程式後生效。';

  @override
  String get echImageAutomaticIp => '自動解析 IP';

  @override
  String get echImageInvalidHost => '請輸入有效網域，不含協定或路徑';

  @override
  String get echImageIpRequired => 'IP 不能留空';

  @override
  String get echImageInvalidIp => '請輸入有效的 IPv4 或 IPv6 位址';

  @override
  String get selectLanguageTooltip => '選擇語言';

  @override
  String get simplifiedChinese => '簡體中文';

  @override
  String get traditionalChineseTaiwan => '繁體中文（台灣）';

  @override
  String get traditionalChineseHongKong => '繁體中文（香港）';

  @override
  String get englishLanguage => 'English';

  @override
  String get recommend => '推薦';

  @override
  String get mine => '我的';

  @override
  String get anime => '動畫';

  @override
  String get community => '社區';

  @override
  String get searchAnimeHint => '搜尋動畫番劇...';

  @override
  String get viewMore => '查看更多';

  @override
  String watchedProgress(Object episode, Object progress) {
    return '看到$episode話 $progress';
  }

  @override
  String get popularAnimeTitle => '熱門動畫';

  @override
  String get fitAuto => '自動填充';

  @override
  String get fitCrop => '裁切填充';

  @override
  String get fitStretch => '拉伸填充';

  @override
  String get buffering => '正在緩衝...';

  @override
  String get loadFailed => '載入失敗';

  @override
  String get updateAvailable => '有版本更新';

  @override
  String get disableAutoUpdate => '取消自動更新';

  @override
  String get updateLater => '稍後更新';

  @override
  String get cancelDownload => '取消下載';

  @override
  String get updateNow => '立即更新';

  @override
  String get updateDownloadHint => '安裝包會在 GitHub 儲存庫中下載，部分地區網路速度較慢，請使用代理改善網路';

  @override
  String get downloading => '正在下載...';

  @override
  String get selectDownloadSource => '請選擇下載地址:';

  @override
  String get checkForUpdates => '檢查更新';

  @override
  String get checkingForUpdates => '正在檢查更新…';

  @override
  String get latestVersion => '目前已是最新版本';

  @override
  String get downloadFailed => '下載失敗';

  @override
  String updateDownloadFailed(Object error) {
    return '更新下載失敗: $error';
  }

  @override
  String get downloadCancelled => '下載已取消';

  @override
  String get downloadCancelledMessage => '已取消下載';

  @override
  String get downloadComplete => '下載完成';

  @override
  String get packageDownloaded => '安裝包已下載完成';

  @override
  String get openFailed => '開啟失敗';

  @override
  String openFileManagerFailed(Object error) {
    return '無法開啟檔案管理器: $error';
  }

  @override
  String get openPackageFolder => '開啟安裝包資料夾';

  @override
  String get openSourceLicense => '開源授權條款';

  @override
  String get noLicenseInfo => '暫無授權資訊';

  @override
  String get reload => '重新載入';

  @override
  String get todayBroadcast => '今日放送';

  @override
  String get animeScheduleTitle => '新番時間表';

  @override
  String get back => '返回';

  @override
  String get monday => '週一';

  @override
  String get tuesday => '週二';

  @override
  String get wednesday => '週三';

  @override
  String get thursday => '週四';

  @override
  String get friday => '週五';

  @override
  String get saturday => '週六';

  @override
  String get sunday => '週日';

  @override
  String releaseCount(Object count) {
    return '$count 部';
  }

  @override
  String noUpdatesOnWeekday(Object weekday) {
    return '$weekday無番劇更新';
  }

  @override
  String get animeCount => '番劇數量';

  @override
  String get totalWatchers => '總觀看人數';

  @override
  String get communityOnlineTitle => '社群在線';

  @override
  String get communityOnlineSubtitle => '因為熱愛而相聚 · 與更多同好一起看番';

  @override
  String get communityOnlineVersionNotice => '社群在線僅展示 2.6.0+版本 的在線使用者';

  @override
  String get communityConnectionConnected => '已連線 · 即時更新';

  @override
  String get communityConnectionConnecting => '連線中';

  @override
  String get communityConnectionReconnecting => '重新連線中';

  @override
  String get communityConnectionError => '連線失敗';

  @override
  String get communityConnectionDisconnected => '未連線';

  @override
  String get communityConnectionRetry => '重試連線';

  @override
  String get watchingAnimeTitle => '正在觀看的番劇';

  @override
  String watchingAnimeSummary(Object count, Object viewers) {
    return '共 $count 部 · $viewers 人正在觀看';
  }

  @override
  String communityOnlineSummary(Object total, Object anonymous, Object loggedIn) {
    return '總在線 $total 人 · 匿名 $anonymous · 登入 $loggedIn';
  }

  @override
  String get totalOnlineUsers => '總人數';

  @override
  String get anonymousUsers => '匿名';

  @override
  String get loggedInUsers => '登入';

  @override
  String watchingPeople(Object count) {
    return '$count 人在看';
  }

  @override
  String get noUsersWatchingAnime => '目前還沒有使用者正在觀看番劇';

  @override
  String get averageRating => '平均評分';

  @override
  String calendarSummary(Object weekday, Object releases, Object viewers) {
    return '週$weekday上映$releases部,共$viewers人收看';
  }

  @override
  String get noUpdatesToday => '今日沒有番劇更新';

  @override
  String get forumUnderConstruction => '施工中...';

  @override
  String get rankingTitle => '排行榜';

  @override
  String get allYears => '全部年份';

  @override
  String get allMonths => '全部月份';

  @override
  String get all => '全部';

  @override
  String yearSuffix(Object year) {
    return '$year年';
  }

  @override
  String monthSuffix(Object month) {
    return '$month月';
  }

  @override
  String get sortRank => '排名';

  @override
  String get sortTrends => '熱門';

  @override
  String get sortDate => '日期';

  @override
  String get filter => '篩選';

  @override
  String get resetFilters => '重設';

  @override
  String get filterWallpapers => '篩選壁紙';

  @override
  String get sortLabel => '排序方式';

  @override
  String get wallpaperKeywordHint => '輸入番劇關鍵詞';

  @override
  String get rankingEnd => '到底了';

  @override
  String rankingLoadFailed(Object error) {
    return '載入失敗: $error';
  }

  @override
  String get retry => '重試';

  @override
  String get tagsTitle => '標籤';

  @override
  String get detailsTitle => '詳情';

  @override
  String get charactersTitle => '角色';

  @override
  String get charactersLoadFailed => '載入角色資訊失敗';

  @override
  String get noCharacters => '暫無角色資訊';

  @override
  String get characterWorks => '出演作品';

  @override
  String get backToTop => '返回頂部';

  @override
  String get noComments => '暫無吐槽';

  @override
  String get characterWorksLoadFailed => '載入出演作品失敗';

  @override
  String get noCharacterWorks => '暫無出演作品';

  @override
  String get viewDetails => '查看詳情';

  @override
  String get producersTitle => '製作人';

  @override
  String get relatedTitle => '關聯條目';

  @override
  String get commentsTitle => '吐槽';

  @override
  String episodeCount(Object count) {
    return '全$count話';
  }

  @override
  String get confirmAllWatched => '確認全部看過';

  @override
  String get confirmAllWatchedMessage => '確定要將此番劇的全部劇集標記為看過嗎？';

  @override
  String get markAllWatchedSuccess => '已將全部劇集標記為看過';

  @override
  String loadedEpisodes(Object count) {
    return '已載入 $count 集';
  }

  @override
  String get allWatched => '全部看過';

  @override
  String yourRating(Object rating) {
    return '你的評分:$rating';
  }

  @override
  String ratingCount(Object count) {
    return '($count)人評分';
  }

  @override
  String collectionCount(Object count) {
    return '$count收藏/';
  }

  @override
  String watchingCount(Object count) {
    return '$count在看/';
  }

  @override
  String droppedCount(Object count) {
    return '$count拋棄';
  }

  @override
  String get pleaseLogin => '請先登入';

  @override
  String get loginBeforeDanmaku => '請先登入後再發送彈幕';

  @override
  String get tip => '提示';

  @override
  String get danmakuSent => '彈幕發送成功';

  @override
  String get danmakuUnsupported => '目前狀態不支援發送彈幕';

  @override
  String get episodeSelection => '選集';

  @override
  String get subjectStillsTitle => '預覽圖';

  @override
  String get switchToList => '切換到列表';

  @override
  String get switchToGrid => '切換到網格';

  @override
  String get fetchingEpisodes => '正在取得劇集...';

  @override
  String get episodeLoadFailed => '劇集載入失敗';

  @override
  String get noEpisodeData => '暫無章節資料';

  @override
  String get updatedProgress => '已更新觀看進度';

  @override
  String get updateFailed => '更新失敗';

  @override
  String commentCount(Object count) {
    return '評論數 $count';
  }

  @override
  String get commentLoadFailed => '評論載入失敗';

  @override
  String get defaultSort => '預設';

  @override
  String get commentsAction => '評論';

  @override
  String get danmakuSource => '彈幕來源:';

  @override
  String totalDanmaku(Object count) {
    return '總載入($count)條彈幕';
  }

  @override
  String get switchDanmaku => '切換彈幕';

  @override
  String get enterTitle => '請輸入標題';

  @override
  String get searchResults => '搜尋結果:';

  @override
  String get cancel => '取消';

  @override
  String get submit => '提交';

  @override
  String get noDanmakuEpisodes => '暫無劇集資料';

  @override
  String get close => '關閉';

  @override
  String get videoSource => '資料源';

  @override
  String get autoSelectingResource => '正在自動選擇資源';

  @override
  String get switchSource => '切換來源';

  @override
  String get chooseLocalVideo => '選擇本機影片';

  @override
  String get preparingLocalVideo => '正在準備本機影片';

  @override
  String get localVideoSource => '本機影片';

  @override
  String get videoSourceResolving => '正在解析影片來源…';

  @override
  String get videoSourceReady => '來源解析完成，正在準備播放…';

  @override
  String get openingLocalVideo => '正在開啟本機影片…';

  @override
  String get videoSourceResolutionTimedOut => '影片解析逾時，請重試。';

  @override
  String get videoSourceResolutionFailed => '影片解析失敗，請切換影片來源後重試。';

  @override
  String get localVideoNoTrack => '所選檔案沒有可播放的視訊軌，請選擇影片檔案。';

  @override
  String get localVideoValidationTimedOut => '檢查影片逾時。檔案可能已損毀，或目前的播放器核心不支援該格式或編碼。請重試或切換核心。';

  @override
  String get localVideoOpenFailed => '無法開啟本機影片。檔案可能無法讀取、已損毀，或目前的播放器核心不支援。請選擇其他檔案或切換核心。';

  @override
  String get localVideoPlaybackFailed => '本機影片播放失敗，請選擇其他檔案或切換播放器核心。';

  @override
  String get onlineVideoPlaybackFailed => '影片播放失敗，請切換影片來源後重試。';

  @override
  String get sourceActions => '資料源操作';

  @override
  String get openPlaybackPage => '在瀏覽器開啟播放頁面';

  @override
  String get copySourceLink => '複製資料源連結';

  @override
  String get copied => '已複製';

  @override
  String get sourceLinkCopied => '資料源連結已複製';

  @override
  String lineLabel(Object line) {
    return '線路: $line';
  }

  @override
  String get recommendationsTitle => '相關推薦';

  @override
  String get recommendationAd => '廣告';

  @override
  String get recommendationLoadFailed => '推薦資料取得失敗';

  @override
  String get videoSettingsTitle => '影片設定';

  @override
  String get playbackInfoTitle => '播放資訊';

  @override
  String get playbackInfoStatus => '狀態';

  @override
  String get playbackInfoMediaTitle => '標題';

  @override
  String get playbackInfoEpisode => '集數';

  @override
  String get playbackInfoVideoUrl => '影片 URL';

  @override
  String get playbackInfoUserAgent => 'User-Agent';

  @override
  String get playbackInfoProgress => '進度';

  @override
  String get playbackInfoResolution => '解析度';

  @override
  String get playbackInfoFrameRate => '影格率';

  @override
  String get playbackInfoVideoCodec => '影片編碼';

  @override
  String get playbackInfoVideoBitrate => '影片位元率';

  @override
  String get playbackInfoAudioCodec => '音訊編碼';

  @override
  String get playbackInfoAudioBitrate => '音訊位元率';

  @override
  String get playbackInfoAudioFormat => '音訊格式';

  @override
  String get playbackInfoInputRate => '即時輸入';

  @override
  String get playbackInfoIdle => '閒置';

  @override
  String get playbackInfoPlaying => '播放中';

  @override
  String get paused => '已暫停';

  @override
  String get playbackInfoCompleted => '已播畢';

  @override
  String get playbackInfoSwitchingKernel => '正在切換核心';

  @override
  String get playbackInfoSoftwareDecoding => '軟體解碼';

  @override
  String get scheduledOff => '定時關閉';

  @override
  String minutesUnit(Object count) {
    return '$count分鐘';
  }

  @override
  String hoursUnit(Object count) {
    return '$count小時';
  }

  @override
  String hoursMinutesUnit(Object hours, Object minutes) {
    return '$hours小時$minutes分鐘';
  }

  @override
  String get confirm => '確定';

  @override
  String get moreSettingsBuilding => '更多設定正在施工中...';

  @override
  String get lockPlayerControls => '鎖定播放控制項';

  @override
  String get unlockPlayerControls => '解鎖播放控制項';

  @override
  String get exitFullscreen => '退出全螢幕';

  @override
  String skipSeconds(Object seconds) {
    return '跳過$seconds秒';
  }

  @override
  String get settings => '設定';

  @override
  String get turnOffDanmaku => '關閉彈幕';

  @override
  String get turnOnDanmaku => '開啟彈幕';

  @override
  String get danmakuSettings => '彈幕設定';

  @override
  String get loginToSendDanmaku => '登入後才能發送彈幕';

  @override
  String get pause => '暫停';

  @override
  String get play => '播放';

  @override
  String get nextEpisode => '下一集';

  @override
  String get playbackRate => '倍速';

  @override
  String get sendDanmakuHint => '發送彈幕...';

  @override
  String waitToSendDanmaku(Object seconds) {
    return '請等待$seconds秒後再發…';
  }

  @override
  String get collectionPlanToWatch => '想看';

  @override
  String get collectionWatched => '看過';

  @override
  String get collectionWatching => '在看';

  @override
  String get collectionOnHold => '擱置';

  @override
  String get collectionAbandoned => '拋棄';

  @override
  String get cancelCollection => '取消收藏';

  @override
  String get searchCollection => '搜尋收藏';

  @override
  String get filterCollection => '篩選收藏';

  @override
  String get collectionSortWatch => '最近';

  @override
  String get collectionKeywordHint => '輸入收藏關鍵字';

  @override
  String get search => '搜尋';

  @override
  String get imageSearch => '圖片搜尋';

  @override
  String get switchToUploadImage => '改為上傳圖片檔案';

  @override
  String get switchToImageUrl => '改為輸入圖片 URL';

  @override
  String get searching => '搜尋中...';

  @override
  String get startSearch => '開始搜尋';

  @override
  String get tapToSelectImage => '點選選擇圖片';

  @override
  String get supportedImageFormats => '支援 JPG、PNG、WEBP 格式';

  @override
  String get imagePreviewFailed => '圖片預覽失敗';

  @override
  String get imageSelected => '已選擇圖片';

  @override
  String get tapToReselectImage => '點選可重新選擇圖片';

  @override
  String get reselect => '重新選擇';

  @override
  String get enterImageUrl => '請輸入圖片連結';

  @override
  String get clear => '清除';

  @override
  String get enterImageUrlToPreview => '輸入圖片連結後預覽';

  @override
  String get imageLoadFailed => '圖片載入失敗';

  @override
  String get checkImageUrl => '請檢查連結是否有效';

  @override
  String get recognizingImage => '正在辨識圖片';

  @override
  String get matchingAnimeFromImage => '請稍候，正在從截圖中匹配番劇資訊';

  @override
  String get imageSearchResultPlaceholder => '搜尋結果將在這裡顯示';

  @override
  String get noImageSearchResults => '未取得搜尋結果';

  @override
  String get startImageSearchHint => '選擇圖片檔案或輸入圖片連結後開始搜尋';

  @override
  String get recognitionResults => '辨識結果';

  @override
  String get originalAspectRatioTip => '僅支援使用原始比例番劇截圖搜尋結果';

  @override
  String get clearScreenshotTip => '截圖應清晰，避免過度壓縮或新增浮水印';

  @override
  String get searchEnginePoweredBy => '搜尋引擎由 ';

  @override
  String get providesSupport => ' 提供支援';

  @override
  String get searchAnimeByImage => '以圖搜番';

  @override
  String get searchSuggestions => '搜尋建議';

  @override
  String searchResultCount(Object count) {
    return '搜尋到 $count 筆內容';
  }

  @override
  String get enterKeywordToSearch => '輸入關鍵字開始搜尋';

  @override
  String get searchHistory => '搜尋記錄';

  @override
  String get clearAll => '全部清除';

  @override
  String get delete => '刪除';

  @override
  String get refreshFailedRetry => '重新整理失敗，請稍後再試';

  @override
  String get noData => '暫無資料';

  @override
  String get noMore => '沒有更多了';

  @override
  String get loginToCollect => '登入後收藏';

  @override
  String get collectionLoadFailed => '載入失敗，請稍後再試';

  @override
  String get collectionLoadMoreFailed => '載入更多失敗，請稍後再試';

  @override
  String get moreMenu => '更多選單';

  @override
  String get profileLoadFailed => '取得使用者資料失敗';

  @override
  String get profileExpired => '使用者資料已失效';

  @override
  String get noUserProfile => '暫無使用者資料';

  @override
  String get confirmLogout => '確認登出';

  @override
  String get logoutConfirmation => '確定要登出嗎？';

  @override
  String get logout => '登出';

  @override
  String get playbackHistory => '播放記錄';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get refreshCurrentTab => '重新整理目前標籤';

  @override
  String get showUserInfo => '顯示使用者資訊';

  @override
  String get hideUserInfo => '隱藏使用者資訊';

  @override
  String joinedDate(Object date) {
    return '$date加入';
  }

  @override
  String get userInfoSettings => '使用者資訊';

  @override
  String get accountSettings => '帳戶設定';

  @override
  String get appAppearance => '應用程式與外觀';

  @override
  String get themeStyle => '主題樣式';

  @override
  String get playbackResources => '播放資源';

  @override
  String get sourceManagement => '資料來源管理';

  @override
  String get playerSettings => '播放器設定';

  @override
  String get playerShortcuts => '播放器快捷鍵';

  @override
  String get playerShortcutsDescription => '在播放頁面使用以下鍵盤快捷鍵控制播放器。';

  @override
  String get playerShortcutPlayPause => '播放 / 暫停';

  @override
  String get playerShortcutSeekBackward => '快退';

  @override
  String get playerShortcutSeekForward => '快進';

  @override
  String playerShortcutSeekSeconds(int seconds) {
    return '每次 $seconds 秒';
  }

  @override
  String get playerShortcutSpeedUp => '提高播放倍速';

  @override
  String get playerShortcutSpeedDown => '降低播放倍速';

  @override
  String get playerShortcutResetSpeed => '恢復 1× 播放';

  @override
  String get playerShortcutSpeedStep => '倍速調整幅度';

  @override
  String playerShortcutSpeedStepValue(String step) {
    return '每次 $step×';
  }

  @override
  String playerShortcutSeekSecondsRange(int min, int max) {
    return '請輸入 $min～$max 秒的整數';
  }

  @override
  String get playerShortcutVolumeUp => '增加音量';

  @override
  String get playerShortcutVolumeDown => '減少音量';

  @override
  String get playerShortcutPressKey => '請按下按鍵';

  @override
  String get playerShortcutConflict => '該按鍵已被其他功能使用';

  @override
  String get playerShortcutEnterFullscreen => '進入全螢幕';

  @override
  String get playerShortcutScreenshot => '截圖';

  @override
  String get playerShortcutToggleDanmaku => '開關彈幕';

  @override
  String get playerShortcutLongPressFastForward => '長按加速';

  @override
  String get playbackSettings => '播放設定';

  @override
  String get otherSettings => '其他';

  @override
  String get about => '關於';

  @override
  String get projectUpdates => '更新資訊';

  @override
  String get projectWebsite => '專案官網';

  @override
  String get websiteWindowOpened => '官網已在獨立視窗中開啟';

  @override
  String get openWebsiteWindow => '開啟官網視窗';

  @override
  String get projectUpdatesLoadFailed => '更新資訊載入失敗';

  @override
  String get errorLogs => '錯誤日誌';

  @override
  String get errorLogsEmpty => '暫無日誌';

  @override
  String get errorLogsLoadFailed => '載入日誌失敗';

  @override
  String get errorLogsClear => '清空日誌';

  @override
  String get errorLogsClearConfirmation => '確定要清空日誌嗎？';

  @override
  String get errorLogsCopy => '複製日誌';

  @override
  String get errorLogsCopied => '已複製到剪貼簿';

  @override
  String get errorLogsCleared => '日誌已清空';

  @override
  String get errorLogsClearFailed => '清空日誌失敗';

  @override
  String get errorLogsCopyFailed => '複製日誌失敗';

  @override
  String get errorLogsAnalyze => '分析日誌檔案';

  @override
  String get errorLogsOpen => '開啟日誌檔案';

  @override
  String get errorLogsOpenFailed => '開啟日誌檔案失敗';

  @override
  String get errorLogsShareFailed => '分享日誌檔案失敗';

  @override
  String get themeMode => '主題模式';

  @override
  String get darkMode => '深色模式';

  @override
  String get darkModeSubtitle => '深色護眼';

  @override
  String get lightMode => '淺色模式';

  @override
  String get lightModeSubtitle => '明亮清爽';

  @override
  String get followSystem => '跟隨系統';

  @override
  String get autoAdapt => '自動適配';

  @override
  String get themeColor => '主題顏色';

  @override
  String get fontStyle => '字型樣式';

  @override
  String get customAppFont => '自訂應用程式字型';

  @override
  String get customDanmakuFont => '自訂彈幕字型';

  @override
  String get followAppFont => '跟隨應用程式字型';

  @override
  String get autoNextEpisode => '自動跳轉下一集';

  @override
  String get autoNextEpisodeSubtitle => '播放完成後自動切換到下一集';

  @override
  String get adBlocker => '過濾廣告';

  @override
  String get adBlockerSubtitle => '過濾影片中插入的廣告片段';

  @override
  String get skipDuration => '跳過時長（秒）';

  @override
  String get skipDurationSubtitle => '用於跳過影片 OP/ED';

  @override
  String get seconds => '秒';

  @override
  String get playbackProgress => '播放進度';

  @override
  String get saveEpisodeProgress => '儲存劇集進度';

  @override
  String get saveEpisodeProgressSubtitle => '播放至90%自動儲存劇集進度，下次從未觀看的劇集開始播放';

  @override
  String get showMiniProgressBar => '顯示迷你進度條';

  @override
  String get showMiniProgressBarSubtitle => '播放器控制項隱藏時，在底部顯示迷你播放進度';

  @override
  String get playbackControl => '播放控制';

  @override
  String get longPressFastForwardSpeed => '長按快進速度';

  @override
  String get danmakuDisplayType => '彈幕顯示類型';

  @override
  String get danmakuChineseConversion => '簡繁轉換';

  @override
  String get danmakuFaceAnalysis => '彈幕避讓';

  @override
  String get danmakuFaceModelDownload => '下載模型';

  @override
  String get inUse => '使用中';

  @override
  String get danmakuFaceModelSelect => '使用此模型';

  @override
  String get danmakuModelApiUnknown => '暫時無法確認模型的 API 版本';

  @override
  String get danmakuModelApiUnsupported => '此模型版本需要更新應用程式';

  @override
  String get danmakuFaceModelDeleteConfirmation => '刪除這個已下載的模型？';

  @override
  String get off => '關閉';

  @override
  String get danmakuChineseToTraditional => '簡體轉繁體';

  @override
  String get danmakuChineseToSimplified => '繁體轉簡體';

  @override
  String get scrollingDanmaku => '滾動彈幕';

  @override
  String get topDanmaku => '頂部彈幕';

  @override
  String get bottomDanmaku => '底部彈幕';

  @override
  String get danmakuSourcePlatform => '彈幕來源平台';

  @override
  String get danmakuStyle => '彈幕樣式';

  @override
  String get danmakuColor => '彈幕顏色';

  @override
  String get showBorder => '顯示邊框';

  @override
  String get fontStroke => '字型描邊';

  @override
  String get showColor => '顯示顏色';

  @override
  String get massiveMode => '密集模式';

  @override
  String get danmakuSpeedTitle => '彈幕速度';

  @override
  String danmakuSpeed(Object percent) {
    return '速度：$percent%';
  }

  @override
  String get opacity => '透明度';

  @override
  String get fontSize => '字型大小';

  @override
  String get fontWeight => '字型粗細';

  @override
  String get displayArea => '顯示區域';

  @override
  String get logoutSuccess => '已登出';

  @override
  String get openAuthorizationFailed => '開啟授權頁面失敗';

  @override
  String get loginStateLoadFailed => '載入登入狀態失敗';

  @override
  String get notLoggedIn => '尚未登入';

  @override
  String get loginToManageAccount => '登入後可管理帳戶資訊、綁定 Bangumi 帳戶';

  @override
  String get login => '登入';

  @override
  String get error => '錯誤';

  @override
  String get moreActions => '更多操作';

  @override
  String get unableOpenLink => '無法開啟連結';

  @override
  String get websiteLinkCopied => '網站連結已複製到剪貼簿';

  @override
  String saveImageFailed(Object error) {
    return '儲存圖片失敗: $error';
  }

  @override
  String get openInBrowser => '在瀏覽器中查看';

  @override
  String get downloadCover => '下載封面';

  @override
  String get copyWebsite => '複製網站連結';

  @override
  String get loginSuccess => '登入成功';

  @override
  String get welcomeTo => '歡迎來到 ';

  @override
  String get loginToManageCollection => '登入後管理收藏';

  @override
  String get email => '電子郵件';

  @override
  String get password => '密碼';

  @override
  String get enterEmail => '請輸入電子郵件';

  @override
  String get invalidEmail => '請輸入有效的電子郵件';

  @override
  String get enterPassword => '請輸入密碼';

  @override
  String get passwordMinLength => '密碼至少需要 6 位';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get forgotPassword => '忘記密碼';

  @override
  String get loggingIn => '登入中...';

  @override
  String get bangumiAuthorizeLogin => 'Bangumi 授權登入';

  @override
  String get bangumi => 'Bangumi';

  @override
  String get noAccount => '還沒有帳號？';

  @override
  String get registerNow => '立即註冊';

  @override
  String get authorizeLogin => '授權登入';

  @override
  String get registerAccount => '註冊帳戶';

  @override
  String get registerSuccess => '註冊成功';

  @override
  String get registerTitle => '註冊';

  @override
  String get createAccount => '建立帳號';

  @override
  String get registerSubtitle => '加入 AnimeFlow，同步你的追番體驗';

  @override
  String get enterGraphicCaptcha => '請先填寫圖形驗證碼';

  @override
  String get emailCodeSent => '驗證碼已寄出，請查收電子郵件';

  @override
  String get invalidEmailFormat => '電子郵件格式不正確';

  @override
  String get confirmPassword => '確認密碼';

  @override
  String get passwordLengthRange => '密碼長度需在 6-30 位之間';

  @override
  String get enterConfirmPassword => '請再次輸入密碼';

  @override
  String get passwordMismatch => '兩次輸入的密碼不一致';

  @override
  String get emailVerificationCode => '電子郵件驗證碼';

  @override
  String get enterEmailCode => '請輸入電子郵件驗證碼';

  @override
  String get emailCodeLength => '驗證碼必須為 6 位數字';

  @override
  String get haveAccountBackToLogin => '已有帳號？返回登入';

  @override
  String get accountInfo => '帳戶資訊';

  @override
  String get thirdPartyAccounts => '第三方帳戶';

  @override
  String get accountActions => '帳戶操作';

  @override
  String get nicknameUpdated => '暱稱已更新';

  @override
  String get waitingBangumiAuthorization => '正在等待 Bangumi 授權結果...';

  @override
  String get authorizing => '授權中...';

  @override
  String get bound => '已綁定';

  @override
  String get unbound => '未綁定';

  @override
  String get loading => '載入中...';

  @override
  String get bindStatusLoadFailed => '取得綁定狀態失敗';

  @override
  String get bindBangumiHint => '綁定 Bangumi 後可雙向同步收藏資料';

  @override
  String get bindBangumiAccount => '綁定 Bangumi 帳戶';

  @override
  String get confirmUnbind => '確認解除綁定';

  @override
  String get unbindConfirmation => '確定要解除綁定 Bangumi 帳戶嗎？解除後可能影響部分功能。';

  @override
  String get confirmUnbindAction => '確定解除綁定';

  @override
  String get unbind => '解除綁定';

  @override
  String get bangumiBindSuccessHint => 'Bangumi 授權與綁定應可正常使用。';

  @override
  String get bangumiBindFailureHint => '授權或綁定 Bangumi 時，建議開啟 VPN 或 Proxy 後再試。';

  @override
  String version(Object version) {
    return '版本 $version';
  }

  @override
  String get autoUpdate => '自動更新';

  @override
  String get openSource => '開源地址';

  @override
  String get unableOpenWeb => '無法開啟網頁';

  @override
  String get deviceUnsupportedWeb => '你的裝置可能不支援此功能';

  @override
  String get thanks => '鳴謝';

  @override
  String get privacyPolicy => '隱私政策';

  @override
  String get specialThanks => '特別鳴謝';

  @override
  String get thanksDescription => '感謝以下優秀的開源專案和技術支援，讓 AnimeFlow 變得更好';

  @override
  String get kazumiWebViewSupport => 'Kazumi 專案提供的 WebView 技術支援';

  @override
  String get mediaKitDescription => '跨平台影片播放器，支援高品質影片播放';

  @override
  String get echHttpDescription => '提供 ECH 支援，改善圖片載入體驗';

  @override
  String get canvasDanmakuDescription => '彈幕插件，提供流暢的彈幕繪製';

  @override
  String get dandanplayDescription => '提供豐富的彈幕資料來源';

  @override
  String get bangumiDescription => '提供番劇資訊和使用者資料同步服務';

  @override
  String get anime4kDescription => '超解析度技術，提升影片畫質';

  @override
  String get traceMoeDescription => '提供以圖識別番劇功能';

  @override
  String get sponsor => '贊助';

  @override
  String get sponsorHeroTitle => '支持 AnimeFlow';

  @override
  String get sponsorHeroDescription =>
      'AnimeFlow 始終堅持免費、開源、無廣告。你的每一份支持，都會用於伺服器與頻寬開銷、持續開發與維護，讓這個專案走得更遠。';

  @override
  String get sponsorReasonsTitle => '你的支持用在哪裡';

  @override
  String get sponsorReasonsDescription =>
      '伺服器與頻寬：番劇資料、外掛與版本更新都依賴伺服器與 CDN，贊助用於分擔這些持續開銷。\n持續開發與維護：修復問題、適配新平台，打磨播放器、彈幕與外掛體驗。\n保持純粹：拒絕開屏廣告、不販售使用者資料，贊助是讓專案健康運轉的最好方式。';

  @override
  String get sponsorMethodsTitle => '贊助方式';

  @override
  String get sponsorAfdian => '愛發電';

  @override
  String get sponsorAfdianDescription => '適合長期支持，可按月贊助，也能留下你的暱稱。';

  @override
  String get sponsorAlipay => '支付寶';

  @override
  String get sponsorAlipayDescription => '掃碼或轉帳，一次性支持，方便快速。';

  @override
  String get sponsorWechat => '微信讚賞';

  @override
  String get sponsorWechatDescription => '掃碼讚賞，金額隨心。';

  @override
  String get sponsorGithub => 'GitHub Sponsors';

  @override
  String get sponsorGithubDescription => '面向開發者，支持按月贊助並展示在個人主頁。';

  @override
  String get sponsorUnavailable => '該贊助管道即將開放，敬請期待';

  @override
  String get sponsorFooterTitle => '感謝每一份支持';

  @override
  String get sponsorFooterDescription => '無論金額多少，都謝謝你願意支持 AnimeFlow ❤️ 點個 Star、幫忙宣傳或回報問題，同樣是最好的支持。';

  @override
  String fontRefreshFailed(Object error) {
    return '重新整理失敗：$error';
  }

  @override
  String get refreshFontList => '重新整理字型列表';

  @override
  String get localFonts => '本機字型';

  @override
  String get importFont => '匯入字型';

  @override
  String fontFormats(int limit) {
    return '支援 TTF、OTF 和 TTC 檔案，單一檔案最大 $limit MiB';
  }

  @override
  String fontTooLarge(int limit) {
    return '字型檔案不能超過 $limit MiB';
  }

  @override
  String get fontImported => '字型已匯入';

  @override
  String get invalidFontFile => '請選擇有效的 TTF、OTF 或 TTC 字型檔案';

  @override
  String get fontImportFailed => '匯入失敗，請檢查檔案是否可讀及儲存空間是否足夠';

  @override
  String get fontLibrary => '字型庫';

  @override
  String get currentFont => '目前字型';

  @override
  String get currentFontPreview => '目前效果';

  @override
  String get onlineFonts => '線上字型';

  @override
  String get noDownloadedFonts => '尚未下載任何字型';

  @override
  String get applyFontAction => '套用';

  @override
  String get fontMirrorLabel => '字型下載線路';

  @override
  String get fontMirrorSubtitle => '用於字型列表、預覽與下載';

  @override
  String get fontDelayHint => '新上架的字型可能會延遲顯示';

  @override
  String get fontRestartHint => '如果字型效果沒有完整顯示，請重新啟動應用程式';

  @override
  String get noOtherFonts => '暫無其他可用字型';

  @override
  String get downloadedOrphanFonts => '本機已下載（遠端已下架）';

  @override
  String get orphanFontDescription => '以下字型不再出現在遠端儲存庫，但本機仍保留字型檔案。可在此處直接刪除或繼續套用。';

  @override
  String get fontListLoadFailed => '載入字型列表失敗';

  @override
  String get systemFontSubtitle => '使用系統預設字型';

  @override
  String fontAuthorInfo(Object author, Object size) {
    return '$author · $size';
  }

  @override
  String get downloadFont => '下載字型';

  @override
  String get appliedFont => '已套用，點擊取消使用';

  @override
  String get applyFont => '點擊套用此字型';

  @override
  String get deleteDownloadedFont => '刪除已下載字型';

  @override
  String get downloadFontFailedRetry => '下載失敗，點擊重試';

  @override
  String get deleteFont => '刪除字型';

  @override
  String deleteSelectedFontConfirmation(Object fontName) {
    return '將刪除「$fontName」的本機檔案，並恢復為系統字型，確定繼續？';
  }

  @override
  String deleteFontConfirmation(Object fontName) {
    return '確定刪除「$fontName」的本機字型檔案？';
  }

  @override
  String get previewLoadFailed => '預覽載入失敗';

  @override
  String get fontPreviewHeadline => '歡迎使用 AnimeFlow';

  @override
  String get orphanFontAvailable => '遠端儲存庫已下架，仍可繼續使用本機字型';

  @override
  String get orphanFontMissing => '本機字型檔案已遺失，可在此處清理記錄';

  @override
  String get confirmDelete => '確認刪除';

  @override
  String deleteSourceConfirmation(Object name) {
    return '確定要刪除資料來源 \"$name\" 嗎？此操作不可復原。';
  }

  @override
  String get deleteSuccess => '刪除成功';

  @override
  String get deleteFailed => '刪除失敗';

  @override
  String sourceDeleted(Object name) {
    return '資料來源 \"$name\" 已被刪除';
  }

  @override
  String sourceDeleteFailed(Object error, Object name) {
    return '刪除資料來源 \"$name\" 時發生錯誤：$error';
  }

  @override
  String get downloadConfig => '下載設定';

  @override
  String get addSource => '新增資料來源';

  @override
  String get editSource => '編輯資料來源';

  @override
  String get saveFailed => '儲存失敗';

  @override
  String dataSaveFailed(Object error) {
    return '資料儲存失敗：$error';
  }

  @override
  String get fieldRequired => '此欄位不能為空';

  @override
  String get versionNumber => '版本號';

  @override
  String get versionExample => '例如（1.0.0）';

  @override
  String get sourceName => '名稱';

  @override
  String get sourceNameHint => '網站名稱，請使用唯一值以避免覆蓋其他設定。';

  @override
  String get iconLink => '圖示連結';

  @override
  String get websiteLink => '網站連結';

  @override
  String get websiteLinkHint => '網站主連結，避免以 / 結尾。';

  @override
  String get searchLink => '搜尋連結';

  @override
  String searchLinkHint(Object keyword) {
    return '使用 $keyword 搜尋關鍵字，例如：https://dm.xifanacg.com/search.html?wd=$keyword';
  }

  @override
  String get searchContentList => '搜尋內容列表';

  @override
  String get searchListName => '搜尋列表名稱';

  @override
  String get searchListLink => '搜尋列表連結';

  @override
  String get lineName => '線路名稱';

  @override
  String get episodeList => '劇集列表';

  @override
  String get episode => '劇集';

  @override
  String get episodeHint => '從劇集列表資料中取得劇集連結的 XPath';

  @override
  String get antiCrawlerOptional => '反爬蟲／驗證碼（可選）';

  @override
  String get enableWebViewCaptcha => '啟用 WebView 驗證碼處理';

  @override
  String get webViewCaptchaSubtitle => '搜尋觸發驗證碼時，使用 WebView 完成驗證並儲存 Cookie';

  @override
  String get captchaType => '驗證類型';

  @override
  String get imageCaptchaManual => '圖片驗證碼（手動輸入）';

  @override
  String get autoClickCaptcha => '自動點擊驗證按鈕';

  @override
  String get captchaImageXPath => '驗證碼圖片 XPath';

  @override
  String get captchaImageXPathHint => '在 WebView 中定位驗證碼圖片元素';

  @override
  String get captchaInputXPath => '驗證碼輸入框 XPath';

  @override
  String get captchaInputXPathHint => '供使用者在 WebView 中輸入驗證碼的 input 元素';

  @override
  String get submitCaptchaXPath => '提交驗證碼按鈕 XPath';

  @override
  String get verifyButtonXPath => '驗證按鈕 XPath';

  @override
  String get submitCaptchaHint => '輸入驗證碼後要點擊的按鈕';

  @override
  String get autoClickCaptchaHint => '偵測到後自動點擊的驗證按鈕（例如「我不是機器人」）';

  @override
  String get downloadSuccess => '下載成功';

  @override
  String pluginDownloaded(Object name) {
    return '外掛 \"$name\" 已下載';
  }

  @override
  String pluginDownloadFailed(Object name, Object error) {
    return '下載外掛 \"$name\" 時發生錯誤：$error';
  }

  @override
  String get updateSuccess => '更新成功';

  @override
  String pluginUpdated(Object name, Object version) {
    return '外掛 \"$name\" 已更新至版本 $version';
  }

  @override
  String pluginUpdateFailed(Object name, Object error) {
    return '更新外掛 \"$name\" 時發生錯誤：$error';
  }

  @override
  String get sharePlugin => '分享外掛';

  @override
  String get importPlugin => '匯入外掛';

  @override
  String pluginShareFailed(Object name, Object error) {
    return '分享外掛 \"$name\" 失敗：$error';
  }

  @override
  String pluginImported(Object name) {
    return '外掛 \"$name\" 已匯入';
  }

  @override
  String pluginImportFailed(Object error) {
    return '匯入外掛失敗：$error';
  }

  @override
  String get copyPlugin => '複製外掛';

  @override
  String get importPluginFile => '從 JSON 檔案匯入外掛';

  @override
  String get pastePlugin => '從剪貼簿匯入外掛';

  @override
  String pluginCopied(Object name) {
    return '外掛 \"$name\" 已複製到剪貼簿';
  }

  @override
  String pluginCopyFailed(Object name, Object error) {
    return '複製外掛 \"$name\" 失敗：$error';
  }

  @override
  String get downloadSources => '下載資料來源';

  @override
  String get downloadSourcesSubtitle => '目前會從 GitHub 儲存庫下載資料來源，請注意網路環境，下拉重新整理資料';

  @override
  String get useMirror => '使用鏡像';

  @override
  String get useMirrorSubtitle => '無法直接連線 GitHub 時開啟，透過鏡像取得外掛列表';

  @override
  String get noDataRefresh => '找不到資料，請重新整理';

  @override
  String get downloaded => '已下載';

  @override
  String get updating => '更新中…';

  @override
  String get update => '更新';

  @override
  String pluginVersionDate(Object version, Object date) {
    return '版本：$version - $date';
  }

  @override
  String get collectionSyncTitle => '收藏同步';

  @override
  String get collectionSyncDescription => '綁定後，AnimeFlow 與 Bangumi 的收藏會雙向同步';

  @override
  String get collectionSyncHint => '當你發現 Bangumi 與 AnimeFlow 收藏不同步時，可以點擊「同步 Bangumi 收藏」進行雙向同步';

  @override
  String get collectionSyncStarted => '收藏同步已開始';

  @override
  String get syncStartFailed => '啟動同步失敗';

  @override
  String get refreshStatus => '重新整理狀態';

  @override
  String get refreshStatusFailed => '重新整理狀態失敗';

  @override
  String syncedItems(Object count) {
    return '已同步 $count 筆';
  }

  @override
  String get syncInProgress => '同步進行中…';

  @override
  String get manualSync => '手動同步';

  @override
  String get syncBangumiCollection => '同步收藏';

  @override
  String get syncStatusLoadFailed => '取得同步狀態失敗';

  @override
  String get syncStatusIdle => '未同步';

  @override
  String get syncStatusRunning => '同步中';

  @override
  String get syncStatusSuccess => '同步完成';

  @override
  String get syncStatusFailed => '同步失敗';

  @override
  String get introduction => '簡介';

  @override
  String get collection => '收藏';

  @override
  String get timeline => '時間軸';

  @override
  String get userInfoUnavailable => '無法取得使用者資訊';

  @override
  String get timelineComingSoon => '時間軸功能即將推出';

  @override
  String get statistics => '統計';

  @override
  String get bio => '個人簡介';

  @override
  String get location => '所在地';

  @override
  String get website => '網站';

  @override
  String get mysteriousUser => '這位使用者很神秘';

  @override
  String get manualSearchResource => '手動搜尋資源';

  @override
  String get searchByAlias => '使用別名搜尋';

  @override
  String get restoreDefaultSearchKeyword => '恢復預設關鍵字';

  @override
  String fetchingResource(Object website) {
    return '正在取得 $website 的資源';
  }

  @override
  String get reSearchingResource => '目前網站正在重新搜尋，請稍候片刻。';

  @override
  String resourceRequestFailed(Object website) {
    return '$website 請求失敗';
  }

  @override
  String resourceNotFoundForSite(Object website) {
    return '$website 暫未搜尋到資源';
  }

  @override
  String get noPlayableSourceHint => '沒有搜尋到可用播放來源。你可以稍後重試，或切換其他網站。';

  @override
  String get searchAgain => '重新搜尋';

  @override
  String get unnamedLine => '未命名線路';

  @override
  String get descending => '降冪';

  @override
  String get ascending => '升冪';

  @override
  String get lineFilter => '線路篩選';

  @override
  String get allLines => '全部線路';

  @override
  String currentEpisodeCount(Object count) {
    return '目前集數($count)';
  }

  @override
  String allEpisodesCount(Object count) {
    return '全集($count)';
  }

  @override
  String get noPlayableSourceForEpisode => '目前劇集沒有可用播放來源';

  @override
  String get episodeNotInResultsHint => '目前選取的劇集不在這些結果中。你可以切換到「全部集數」手動指定資源網站集數。';

  @override
  String get episodeNoSourceHint => '目前劇集沒有找到相符的播放來源。';

  @override
  String get noSelectableEpisodes => '沒有可選集數';

  @override
  String get siteNoEpisodes => '目前網站沒有回傳可用播放集數。';

  @override
  String videoSourceLoadFailed(Object error) {
    return '取得影片來源失敗：$error';
  }

  @override
  String get matchLabel => '相符度：';

  @override
  String get verificationSuccess => '驗證成功';

  @override
  String get verificationRetrying => '正在重新搜尋，請稍候…';

  @override
  String get enterCaptcha => '請輸入驗證碼';

  @override
  String get captchaMayBeWrong => '驗證碼可能有誤，請重新輸入';

  @override
  String siteRequiresCaptcha(Object website) {
    return '$website 需要驗證碼驗證';
  }

  @override
  String get verify => '進行驗證';

  @override
  String siteAutoVerifying(Object website) {
    return '$website 正在自動完成驗證，請稍候';
  }

  @override
  String captchaVerification(Object website) {
    return '$website 驗證碼驗證';
  }

  @override
  String get loadingCaptchaImage => '正在載入驗證碼圖片…';

  @override
  String get imageDecodeFailed => '圖片解碼失敗';

  @override
  String episodeNumber(Object episode) {
    return '第$episode集';
  }

  @override
  String watchedLabel(Object progress) {
    return '觀看$progress';
  }

  @override
  String playEpisode(Object episode) {
    return '$episode';
  }

  @override
  String get downloadsTitle => '下載管理';

  @override
  String get downloadTasksEmpty => '暫無下載任務';

  @override
  String get downloadSelectionTitle => '下載選集';

  @override
  String get downloadResources => '下載資源';

  @override
  String get downloadSettings => '下載設定';

  @override
  String get downloadLocation => '資源下載位置';

  @override
  String get downloadLocationUnavailable => '無法取得下載位置';

  @override
  String get downloadLocationSelect => '選擇下載位置';

  @override
  String get downloadLocationUnsupported => '目前裝置不支援自訂下載位置';

  @override
  String get downloadLocationPermissionDenied => '請授予儲存空間存取權限後再修改下載位置';

  @override
  String get downloadLocationNotWritable => '無法寫入所選目錄，請選擇其他下載位置';

  @override
  String get downloadLocationSelectFailed => '修改下載位置失敗，請重試';

  @override
  String get downloadDirectoryAccessLost => '下載目錄存取權限已失效，請在下載設定中重新選擇目錄並授予權限';

  @override
  String get downloadDirectoryWriteFailed => '下載目錄無法使用或寫入，請檢查儲存裝置、剩餘空間和寫入權限，或在下載設定中重新選擇目錄';

  @override
  String get downloadDanmaku => '同時下載彈幕';

  @override
  String get downloadDanmakuDescription => '下載完成後保存本機彈幕，失敗不影響影片';

  @override
  String get downloadParallelEpisodes => '同時下載劇集數';

  @override
  String get downloadParallelEpisodesDescription => '同時下載的劇集數量';

  @override
  String get downloadParallelSegments => '分片並發數';

  @override
  String get downloadParallelSegmentsDescription => '單集同時下載的影片分片數量';

  @override
  String get downloadWithDanmaku => '含彈幕';

  @override
  String get downloadWithoutDanmaku => '無彈幕';

  @override
  String get expandDownloadEpisodes => '展開劇集';

  @override
  String get collapseDownloadEpisodes => '收起劇集';

  @override
  String selectedEpisodesCount(Object count) {
    return '已選 $count 集';
  }

  @override
  String get startDownload => '開始下載';

  @override
  String get resumeDownload => '繼續下載';

  @override
  String get deleteDownloadTask => '刪除下載任務';

  @override
  String deleteDownloadTaskConfirmation(Object episode) {
    return '確定刪除「$episode」的下載資源嗎？';
  }

  @override
  String downloadTaskProgress(Object completed, Object total) {
    return '已完成 $completed/$total';
  }

  @override
  String get queued => '排隊中';

  @override
  String get downloadResolving => '解析中';

  @override
  String get downloadDownloadingStatus => '下載中';

  @override
  String get downloadCompletedStatus => '已完成';

  @override
  String get downloadFailedStatus => '已失敗';

  @override
  String get resetPassword => '重設密碼';

  @override
  String get newPassword => '新密碼';

  @override
  String get backToLogin => '返回登入';

  @override
  String get resetPasswordDescription => '透過電子郵件驗證碼重設登入密碼，每個電子郵件每天只能重設一次';

  @override
  String get passwordResetSuccess => '密碼重設成功，請使用新密碼登入';

  @override
  String get enterNewPassword => '請輸入新密碼';

  @override
  String get confirmNewPassword => '確認新密碼';

  @override
  String get enterConfirmNewPassword => '請再次輸入新密碼';

  @override
  String get sendEmailCode => '傳送驗證碼';

  @override
  String get enterGraphicCaptchaCode => '輸入6位驗證碼';

  @override
  String get downloadNotificationTitle => 'AnimeFlow 下載';

  @override
  String downloadNotificationStatus(Object active, Object completed, Object total, Object speed) {
    return '正在下載 $active 個任務 · 已完成 $completed/$total · $speed';
  }

  @override
  String get downloadPauseAll => '暫停全部';

  @override
  String downloadSizeProgress(Object downloaded, Object total) {
    return '$downloaded / $total';
  }

  @override
  String get playerKernel => '播放器內核';

  @override
  String get selectPlayerKernel => '選擇播放器內核';

  @override
  String get playerKernelTroubleshootingHint => '播放頁無法播放或發生閃退時，可嘗試切換播放器內核';

  @override
  String get playerKernelSwitchFailed => '播放器內核切換失敗';

  @override
  String get playerKernelMpv => 'Mpv';

  @override
  String get playerKernelMdk => 'MDK';

  @override
  String get hardwareDecoding => '硬體解碼';

  @override
  String get hardwareDecodingHint => '優先使用硬體解碼；切換後會重新載入目前影片。';

  @override
  String get hardwareDecodingFailed => '切換解碼模式失敗';

  @override
  String get danmakuWaitingForVideo => '等待影片載入完畢...';

  @override
  String get danmakuLoading => '彈幕載入中…';

  @override
  String get danmakuSwitching => '正在切換彈幕…';

  @override
  String get collectionSaved => '收藏已儲存';

  @override
  String get collectionSavedLocally => '收藏已儲存，尚未同步到 Bangumi';

  @override
  String get collectionSavedPending => '收藏已儲存，等待同步到 Bangumi，伺服器將自動重試';

  @override
  String get collectionSavedAuthRequired => '收藏已儲存，但尚未同步到 Bangumi；請重新授權後再試';

  @override
  String get collectionSavedConflict => '收藏已儲存，但與 Bangumi 資料存在衝突，自動同步已暫停';

  @override
  String get collectionSavedSynced => '收藏已儲存並同步到 Bangumi';

  @override
  String get collectionSelectType => '請選擇收藏分類';

  @override
  String get syncConflictsTitle => '處理收藏分類衝突';

  @override
  String syncPendingSummary(int conflicts, int failed) {
    return '收藏同步：$conflicts 條衝突，$failed 條失敗';
  }

  @override
  String syncConflictSides(String local, String remote) {
    return 'AnimeFlow：$local · Bangumi：$remote';
  }

  @override
  String get syncUseLocal => '已載入項目採用 AnimeFlow';

  @override
  String get syncUseRemote => '已載入項目採用 Bangumi';

  @override
  String syncSubmitSelected(int count) {
    return '提交已選 $count 項';
  }

  @override
  String get syncLoadMore => '載入更多衝突';

  @override
  String get syncNoConflicts => '目前沒有待選擇的衝突';

  @override
  String get syncAccepted => '選擇已接收，背景正在處理。可關閉此視窗，稍後查看結果。';

  @override
  String get syncResolveFailed => '部分選擇可能已接收。請重新整理核對；變更的項目需重新選擇。';

  @override
  String get syncRefreshRequired => '重新整理後繼續處理';

  @override
  String get syncWaitingConflict => '等待處理衝突';

  @override
  String get syncPartialFailed => '部分失敗';

  @override
  String get syncCancelled => '已取消';

  @override
  String get syncUnknown => '未知狀態，請重新整理';

  @override
  String get syncRetryMessage => '同步暫時失敗，伺服器會自動重試。恢復後繼續檢查衝突。';

  @override
  String get syncBindingChanged => '帳號或 Bangumi 綁定已變更，請關閉後重新開啟。';

  @override
  String get syncOpenConflicts => '處理衝突';

  @override
  String syncSubject(int id) {
    return '項目 $id';
  }

  @override
  String get sectionBasic => '基礎資訊';

  @override
  String get sectionSearch => '搜尋設定';

  @override
  String get sectionChapter => '劇集設定';

  @override
  String get searchModeLabel => '搜尋模式';

  @override
  String get chapterModeLabel => '劇集模式';

  @override
  String get requestMethod => '請求方法';

  @override
  String get requestUrl => '請求網址';

  @override
  String get requestHeaders => '請求標頭（JSON）';

  @override
  String get requestQuery => '查詢參數（JSON）';

  @override
  String get requestBodyType => '請求主體類型';

  @override
  String get requestBody => '請求主體（JSON）';

  @override
  String get bodyTypeNone => '無';

  @override
  String get bodyTypeJson => 'JSON';

  @override
  String get bodyTypeForm => '表單';

  @override
  String get apiListPath => '搜尋結果列表 JSONPath';

  @override
  String get apiNamePath => '名稱 JSONPath';

  @override
  String get apiSourcePath => '連結 JSONPath';

  @override
  String get chapterFormat => '回應格式';

  @override
  String get chapterFormatNested => '嵌套結構';

  @override
  String get chapterFormatDelimited => '分隔符字串';

  @override
  String get apiRoadsPath => '線路列表 JSONPath';

  @override
  String get apiRoadNamePath => '線路名稱 JSONPath';

  @override
  String get apiEpisodesPath => '劇集列表 JSONPath';

  @override
  String get apiEpisodeNamePath => '劇集名稱 JSONPath';

  @override
  String get apiEpisodeUrlPath => '劇集網址 JSONPath';

  @override
  String get apiRoadNamesPath => '線路名稱欄位 JSONPath';

  @override
  String get apiRoadEpisodesPath => '劇集內容欄位 JSONPath';

  @override
  String get apiRoadSeparator => '線路分隔符';

  @override
  String get apiEpisodeSeparator => '劇集分隔符';

  @override
  String get apiFieldSeparator => '欄位分隔符';

  @override
  String get sectionPlayback => '播放設定';

  @override
  String get playbackModeLabel => '播放模式';

  @override
  String get playbackUrlPath => '播放網址 JSONPath';

  @override
  String get playbackRoadVariables => '線路變數（JSON）';

  @override
  String get playbackEpisodeVariables => '劇集變數（JSON）';

  @override
  String get apiVariables => '變數（JSON）';

  @override
  String get apiEpisodePage => '啟用播放頁模板';

  @override
  String get apiEpisodePageUrl => '播放頁網址模板';

  @override
  String get apiEpisodePageQuery => '播放頁查詢參數（JSON）';

  @override
  String get captchaDetectType => '驗證頁偵測方式';

  @override
  String get captchaDetectValue => '驗證頁偵測內容';

  @override
  String get captchaPageUrl => '驗證頁網址';

  @override
  String get captchaDetectText => '文字';

  @override
  String get captchaDetectRegex => '正規表達式';

  @override
  String get invalidJsonFormat => 'JSON 格式不正確';

  @override
  String pluginRequiresNewerClient(Object name) {
    return '外掛 \"$name\" 需要更新 AnimeFlow 後才能使用';
  }

  @override
  String get pluginNeedsNewerClient => '需要更新用戶端';

  @override
  String get voiceActorsTitle => '聲優';

  @override
  String get noVoiceActors => '暫無聲優資訊';

  @override
  String voiceActorCareers(String careers) {
    return '職業：$careers';
  }

  @override
  String get voiceActorCareerSeiyu => '聲優';

  @override
  String get voiceActorCareerActor => '演員';

  @override
  String get voiceActorCareerArtist => '藝人';

  @override
  String get clearImageCache => '清除圖片快取';

  @override
  String get clearImageCacheTitle => '清除圖片快取？';

  @override
  String get clearImageCacheDescription => '圖片會在下次載入時重新下載。影片、紀錄和設定不會刪除。';

  @override
  String get imageCacheCalculating => '正在統計…';

  @override
  String get imageCacheClearing => '正在清除…';

  @override
  String get imageCacheSizeFailed => '統計失敗，請重試';

  @override
  String get imageCacheCleared => '圖片快取已清除';

  @override
  String get imageCacheClearFailed => '清除失敗，請稍後重試';

  @override
  String get popularAnimeUpdateAvailable => '熱門動畫有更新，點擊重新整理';

  @override
  String get cacheUsageTitle => '快取總大小';

  @override
  String get imageCacheLabel => '圖片';

  @override
  String get animeInfoCacheLabel => '條目詳情';

  @override
  String get userDataCacheLabel => '使用者資料';

  @override
  String get cacheSelectAll => '全選';

  @override
  String get cacheDeselectAll => '取消全選';

  @override
  String get cacheSelectedSize => '已選快取';

  @override
  String get clearSelectedCache => '清除所選';

  @override
  String get clearSelectedCacheTitle => '清除所選快取？';

  @override
  String get clearSelectedCacheDescription => '快取會在下次使用時重新載入。下載的影片、觀看紀錄和設定會保留。';

  @override
  String get selectedCacheCleared => '所選快取已清除';

  @override
  String get selectedCacheClearFailed => '部分快取清除失敗，請重試';

  @override
  String get rulesMirrorLabel => '規則下載線路';

  @override
  String get rulesMirrorSubtitle => '用於規則列表、下載與更新';

  @override
  String get updateDownloadRoute => '下載線路';

  @override
  String get updateDownloadRouteHint => '您可以在下方選擇下載線路';

  @override
  String get updatesHeroTitle => '每一次更新，\n都讓體驗更進一步。';

  @override
  String get updatesHeroSubtitle => '查看 AnimeFlow 的版本記錄與改進';

  @override
  String get latest => '最新';

  @override
  String get updatesHistory => '歷史版本';

  @override
  String get updatesScrollHint => '向下捲動查看更多';

  @override
  String get updatesErrorTitle => '暫時無法取得更新';

  @override
  String get updatesErrorHint => '請檢查網路連線，然後重試';

  @override
  String get updatesEmptyTitle => '還沒有更新記錄';

  @override
  String get updatesEmptyHint => '有新版本時，更新資訊會顯示在這裡';

  @override
  String get updatesNoNotes => '暫無更新說明';

  @override
  String get updatesViewGithub => '查看 GitHub 版本';

  @override
  String get introWelcome => '今天，追哪部？';

  @override
  String get introAbout => '在 AnimeFlow 看每週新番，收藏想看的作品。下次開啟，從上次停下的地方接著看。';

  @override
  String get introStationWelcome => '歡迎';

  @override
  String get introStationSources => '播放來源';

  @override
  String get introStationAccount => '帳號';

  @override
  String get introWatchlist => '收藏清單';

  @override
  String get introResume => '繼續觀看';

  @override
  String get introScheduleHint => '按播出日期，看看今天有哪些新番更新。';

  @override
  String get introWatchlistHint => '遇到想看的作品，先收進清單。';

  @override
  String get introResumeHint => '再次開啟劇集，從上次停下的地方繼續。';

  @override
  String get introStart => '開始使用';

  @override
  String get introRules => '選幾個常看的網站';

  @override
  String get introRulesBody => '下載對應規則後，就能從這些網站尋找集數。也可以稍後在設定中新增。';

  @override
  String get introNoRules => '尚未下載規則';

  @override
  String get introNoRulesBody => '至少需要一條規則才能搜尋可播放的集數。你也可以稍後到設定中新增規則。';

  @override
  String get introRulesLater => '稍後下載';

  @override
  String get introChooseRules => '返回選擇';

  @override
  String get introNext => '下一步';

  @override
  String get introAccount => '帶上你的追番清單';

  @override
  String get introAccountBody => '登入後可以在不同裝置上同步收藏。想先看看？訪客也能直接看動畫。';

  @override
  String get introGuest => '以訪客身分進入';
}
