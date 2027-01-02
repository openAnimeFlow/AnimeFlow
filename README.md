<h1 align="center">AnimeFlow</h1>

<p align="center">
  跨平台看番与追番客户端，支持 Android、iOS、Windows、macOS 和 Linux。
</p>

<p align="center">
  <a href="https://github.com/openAnimeFlow/AnimeFlow/releases"><img alt="最新版本" src="https://img.shields.io/github/v/release/openAnimeFlow/AnimeFlow"></a>
  <a href="https://github.com/openAnimeFlow/AnimeFlow/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/openAnimeFlow/AnimeFlow?style=flat"></a>
  <a href="https://github.com/openAnimeFlow/AnimeFlow/network/members"><img alt="GitHub Forks" src="https://img.shields.io/github/forks/openAnimeFlow/AnimeFlow?style=flat"></a>
</p>

<p align="center">
  <a href="https://github.com/openAnimeFlow/AnimeFlow/releases"><strong>下载客户端</strong></a> ·
  <a href="#使用指南">使用指南</a> ·
  <a href="#应用截图">应用截图</a> ·
  <a href="docs/PRIVACY.md">隐私政策</a> ·
  <a href="docs/BUILD.md">从源码构建</a> ·
  <a href="https://github.com/openAnimeFlow/AnimeFlow/issues">反馈问题</a>
</p>

![AnimeFlow 依次检测播放源，找到可用线路后开始播放](assets/features/animeflow-animation.svg)

## 主要功能

| 功能 | 使用方式 |
| --- | --- |
| 找番 | 查看每日放送、热门推荐和排行榜，或用截图通过 trace.moe 识别番剧。 |
| 追番 | 登录 Bangumi 同步收藏，管理追番列表，查看时间胶囊、角色介绍、评论和相关推荐。 |
| 播放 | 在多个数据源和播放线路之间切换，也可以用 XPath 配置自己的数据源。 |
| 弹幕 | 接入 Bilibili、Gamer 和弹弹Play 等弹幕源，支持样式调整、类型筛选和人物避让。 |
| 画质 | 支持 AMD FSR 1.0 和 Anime4K 实时视频超分辨率，可根据设备性能选择档位。 |

即使未登录，AnimeFlow 启动时也会连接在线统计服务。有关在线状态上报、API 请求头中的设备信息和本地设置存储，请参阅[隐私政策](docs/PRIVACY.md)（[English](docs/PRIVACY.md#animeflow-privacy-policy)）。

## 使用指南

在 [GitHub Releases](https://github.com/openAnimeFlow/AnimeFlow/releases) 选择对应平台的安装包。各版本提供的平台和文件以发布页为准。

<details>
<summary>使用 Nix 运行 Linux 版（x86_64）</summary>

社区维护的 Nix 包使用官方 Linux 发布版。

```bash
nix run github:yebei199/AnimeFlow/nix-auto
```

</details>

### 添加数据源

打开 **设置 → 数据源管理**，点击右上角的添加按钮，填写配置后保存。

<details>
<summary>查看配置字段和界面截图</summary>

| 配置项 | 填写内容 |
| --- | --- |
| 基本信息 | 版本号、名称（唯一标识）、图标链接和网站链接 |
| 搜索地址 | 搜索链接，用 `{keyword}` 表示搜索关键词 |
| 搜索结果 | 结果列表、番剧名称和详情链接的 XPath |
| 线路与剧集 | 线路名称、剧集列表和剧集链接的 XPath |

<p align="center">
  <img width="48%" src="assets/features/img_2.png" alt="数据源管理列表">
  <img width="48%" src="assets/features/img.png" alt="添加数据源的配置表单">
</p>

</details>

### 设置弹幕与人物避让

播放器的 **弹幕设置** 可以调整透明度、字号、速度、显示区域、边框、颜色和密集模式，也可以单独显示或隐藏滚动、顶部和底部弹幕。

想让弹幕经过角色时自动淡出，先在 **设置 → 弹幕设置** 下载并选用面部或全身识别模型，再进入播放器的 **弹幕设置**，开启 **弹幕避让**。人物识别在本机实时完成。

<details>
<summary>查看弹幕人物避让效果</summary>

![弹幕经过角色面部时淡出](assets/features/danmaku_face_avoidance.jpg)

</details>

### 开启超分辨率

点击播放器底部的 **超分辨率**。想降低 GPU 负载时，可选 **低功耗 (FSR 1.0)**。Anime4K 的 **轻量档** 使用 CNN S 模型修复画面，并在需要放大时执行一次 2 倍超分。GPU 性能充足时还可尝试 **效率档** 或 **质量档**。可选档位因播放内核和平台而异，放大低分辨率片源时通常更容易看出差别。

## 应用截图

### 桌面端

<p align="center">
  <img width="48%" src="assets/features/desktop/img_2.png" alt="桌面端首页与今日放送">
  <img width="48%" src="assets/features/desktop/img_5.png" alt="桌面端播放与弹幕设置">
</p>

<details>
<summary>查看更多桌面端截图</summary>

<p align="center">
  <img width="48%" src="assets/features/desktop/img_3.png" alt="新番时间表">
  <img width="48%" src="assets/features/desktop/img_4.png" alt="番剧详情与角色介绍">
</p>
<p align="center">
  <img width="48%" src="assets/features/desktop/img_6.png" alt="选择播放源">
  <img width="48%" src="assets/features/desktop/img_7.png" alt="番剧推荐">
</p>
<p align="center">
  <img width="48%" src="assets/features/desktop/img_1.png" alt="番剧搜索结果">
  <img width="48%" src="assets/features/desktop/img_8.png" alt="个人收藏列表">
</p>

</details>

### 移动端

<p align="center">
  <img width="30%" src="assets/features/mobile/img1.png" alt="移动端首页与今日放送">
  <img width="30%" src="assets/features/mobile/img2.png" alt="移动端新番时间表">
  <img width="30%" src="assets/features/mobile/img3.png" alt="移动端番剧详情">
</p>

<details>
<summary>查看更多移动端截图</summary>

<p align="center">
  <img width="30%" src="assets/features/mobile/img4.png" alt="移动端选择剧集">
  <img width="30%" src="assets/features/mobile/img5.png" alt="移动端竖屏播放与选集">
  <img width="30%" src="assets/features/mobile/img6.png" alt="移动端番剧推荐">
</p>
<p align="center">
  <img width="30%" src="assets/features/mobile/img7.png" alt="移动端个人主页与收藏">
  <img width="30%" src="assets/features/mobile/img8.png" alt="移动端社区动态">
  <img width="30%" src="assets/features/mobile/img9.png" alt="移动端账户设置">
</p>

</details>

## 开发与贡献

- [构建指南](docs/BUILD.md) 涵盖环境准备、API 签名配置、本地调试和各平台打包命令。
- 修改业务模块前，请阅读[功能模块架构规范](docs/ARCHITECTURE.md)。
- 欢迎提交 [Issue](https://github.com/openAnimeFlow/AnimeFlow/issues) 或 [Pull Request](https://github.com/openAnimeFlow/AnimeFlow/pulls)。反馈播放问题时，请附上系统、客户端版本和复现步骤。

## 致谢

感谢以下项目和服务为 AnimeFlow 提供支持。

- [Bangumi](https://bangumi.tv/) 提供番剧资料和收藏同步。
- [弹弹Play](https://www.dandanplay.com/) 提供弹幕接口。
- [Anime4K](https://github.com/bloc97/Anime4K) 提供实时视频超分辨率算法。
- [AMD FidelityFX Super Resolution 1.0](https://github.com/GPUOpen-Effects/FidelityFX-FSR) 提供了低功耗视频超分辨率着色器。
- [trace.moe](https://trace.moe) 提供截图识别服务。
- [ech_http](https://github.com/ech-research/ech_http) 提供 ECH 支持。

## 许可证

许可条款见 [LICENSE.txt](LICENSE.txt)。本项目仅供学习交流使用，请遵守相关法律法规，尊重版权。
