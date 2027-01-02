# AnimeFlow 隐私政策

[English](#animeflow-privacy-policy)

本文说明在线状态统计、发往 `ligg.top` 的 API 请求头，以及客户端通过 `AppSettings` 保存的本地数据。

## 1. 在线状态统计（WebSocket）

应用启动时，即使未登录，也会连接 `wss://ligg.top/api/v1/presence/ws`。服务用这些消息统计当前在线人数、各番剧的观看人数和正在观看的番剧。

每条客户端消息都包含协议版本 `v`、消息类型 `type` 和用于匹配响应的请求标识 `requestId`。其他字段按消息类型发送：

| 消息 | 发送的数据及用途 |
| --- | --- |
| `presence.hello` | 建立连接时发送初始序号 `seq: 0`、访客标识 `visitorId`、在线状态标识 `presenceId`、操作系统类型 `clientType`、可用时的应用版本 `appVersion` 和当前番剧 ID `subjectId`。有登录凭证时附带 `auth`，用于关联账号。 |
| `presence.update` | 发送消息序号 `seq` 和当前番剧 ID `subjectId`，用于按顺序更新观看状态。没有正在观看的条目时，ID 为 `null`。 |
| `presence.ping` | 仅发送公共字段作为心跳，告知服务连接仍然有效。 |
| `presence.reauth` | 发送新的 `auth` 更新登录身份，或发送 `null` 清除身份关联。 |
| `presence.offline` | 仅发送公共字段，通知服务结束在线状态。 |

`auth` 包含认证方案 `scheme` 和访问令牌 `accessToken`。两个在线统计标识均由客户端随机生成，分别以 `v_` 和 `p_` 开头，后接 UUID v4。应用会在后续启动时复用它们，因此服务可以关联同一访客的多次连接。

源码：[启动入口](../lib/app/bootstrap.dart) · [标识生成与连接配置](../lib/core/presence/presence_service.dart) · [消息字段](../lib/core/presence/presence_protocol.dart) · [消息发送与心跳](../lib/core/presence/presence_web_socket_session.dart) · [服务地址](../lib/core/network/api_path.dart)

## 2. 发往 ligg.top 的 User-Agent 请求头

通过 `DioFactory.animeFlowDio` 向 `https://ligg.top` 发起 API 请求时，如果请求尚未设置 `User-Agent`，拦截器会调用 `Utils.getCurrentUserAgent()` 生成该请求头，并在该 Dio 实例中复用结果。生成或校验失败时使用 `AnimeFlow/unknown`。

Windows 示例（虚构数据）：

```http
User-Agent: AnimeFlow/1.2.3 (Windows 11; build 26100; windows_x64; HOME-PC; zh-CN)
```

服务可据此识别应用版本、运行环境和系统语言区域。示例中的 `HOME-PC` 是计算机名，`zh-CN` 来自系统区域设置。

各平台在括号内依次写入以下内容，最后追加系统语言区域：

| 平台 | 平台字段 |
| --- | --- |
| Android | Android 版本、SDK 级别、制造商和型号、首选 ABI（缺失时使用运行时架构） |
| iOS | 系统版本、标为 build 的内核发行版本、硬件型号标识、设备名称 |
| Windows | 系统显示版本、内部版本号、运行时架构、计算机名 |
| macOS | 系统版本、内核版本、运行时架构、计算机名 |
| Linux | 发行版版本、构建 ID、运行时架构、发行版显示名称 |

生成时会转义括号和反斜杠，将控制字符替换为空格、非 ASCII 字符替换为 `?`，并将语言区域中的下划线替换为连字符。

源码：[DioFactory.animeFlowDio 请求拦截器](../lib/core/network/core/dio_factory.dart) · [Utils.getCurrentUserAgent()](../lib/core/utils/utils.dart)

## 3. 本地存储

AnimeFlow 会将番剧资料、剧集信息和图片缓存在本地，以加快再次打开相关页面时的加载速度。应用也会在本地保存[偏好设置](../lib/core/settings/app_settings.dart)，方便下次启动时恢复。

# AnimeFlow Privacy Policy

[简体中文](#animeflow-隐私政策)

This policy covers online presence statistics, API request headers sent to `ligg.top`, and data saved locally through `AppSettings`.

## 1. Online presence statistics (WebSocket)

At startup, the app connects to `wss://ligg.top/api/v1/presence/ws` even when you are signed out. The service uses these messages to count online users, count viewers per title, and show which titles people are watching.

Every client message includes a protocol version (`v`), a message type (`type`), and a request identifier (`requestId`) to match responses to requests.

| Message | Additional data and purpose |
| --- | --- |
| `presence.hello` | Establishes the initial state with sequence number `seq: 0`, visitor ID `visitorId`, presence ID `presenceId`, operating system `clientType`, app version `appVersion` when available, and current title ID `subjectId`. When credentials are available, `auth` associates the connection with an account. |
| `presence.update` | Sends a sequence number (`seq`) and the current title ID (`subjectId`) to apply viewing status changes in order. The ID is `null` when no title is playing. |
| `presence.ping` | Sends only the common fields as a heartbeat to indicate that the connection is active. |
| `presence.reauth` | Sends updated `auth` credentials to refresh the account association, or `null` to clear it. |
| `presence.offline` | Sends only the common fields to tell the service that the client is going offline. |

The `auth` object contains the authentication scheme (`scheme`) and access token (`accessToken`). The client generates two random UUIDs (version 4), prefixing the visitor ID with `v_` and the presence ID with `p_`. It reuses both across restarts, allowing the service to link multiple connections to the same visitor.

Source code: [Startup](../lib/app/bootstrap.dart) · [ID generation and connection settings](../lib/core/presence/presence_service.dart) · [Message fields](../lib/core/presence/presence_protocol.dart) · [Messages and heartbeats](../lib/core/presence/presence_web_socket_session.dart) · [Service endpoint](../lib/core/network/api_path.dart)

## 2. User-Agent header sent to ligg.top

For API requests to `https://ligg.top` through `DioFactory.animeFlowDio`, the request interceptor calls `Utils.getCurrentUserAgent()` if the request lacks a `User-Agent` header. It reuses the result for that Dio instance. If generation or validation fails, it uses `AnimeFlow/unknown`.

Windows example with fictional values:

```http
User-Agent: AnimeFlow/1.2.3 (Windows 11; build 26100; windows_x64; HOME-PC; zh-CN)
```

The header identifies the app version, operating environment and system locale. In this example, `HOME-PC` is the computer name and `zh-CN` is the system locale. **Device and computer names may contain personal information such as your name.**

The fields inside the parentheses appear in the order shown below, followed by the system locale.

| Platform | Platform fields |
| --- | --- |
| Android | Android version, SDK level, manufacturer and model, preferred ABI (runtime architecture if unavailable) |
| iOS | System version, kernel release labeled as build, hardware model identifier, device name |
| Windows | OS display version, build number, runtime architecture, computer name |
| macOS | OS version, kernel version, runtime architecture, computer name |
| Linux | Distribution version, build ID, runtime architecture, distribution display name |

The client escapes parentheses and backslashes, replaces control characters with spaces and non-ASCII characters with `?`, and converts underscores in the locale to hyphens.

Source code: [DioFactory.animeFlowDio request interceptor](../lib/core/network/core/dio_factory.dart) · [Utils.getCurrentUserAgent()](../lib/core/utils/utils.dart)

## 3. Local storage

AnimeFlow caches title details, episode information and images on your device so pages load faster when you revisit them. It also saves your [app settings](../lib/core/settings/app_settings.dart) locally to restore your preferences at startup.
