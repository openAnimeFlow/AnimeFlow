# 从源码构建 AnimeFlow

[返回项目首页](../README.md) · [查看持续集成配置](../.github/workflows/build.yml)

## 准备环境

Flutter 和 Dart 版本以 [pubspec.yaml](../pubspec.yaml) 的 `environment` 为准。当前项目指定 Flutter `3.50.1`，Dart SDK 约束为 `>=3.3.4 <4.0.0`。

| 目标平台 | 构建环境 |
| --- | --- |
| Android | Android SDK 和 JDK，项目 CI 使用 JDK 21 |
| iOS、macOS | macOS 和 Xcode |
| Windows、Linux | 对应系统的 Flutter 桌面开发工具链 |

运行 `flutter doctor` 检查目标平台的工具链，再获取源码和依赖。

```bash
git clone https://github.com/openAnimeFlow/AnimeFlow.git
cd AnimeFlow
flutter pub get
```

## 配置 API 签名

客户端通过[编译期变量](../lib/core/network/core/api_signature.dart)读取应用 ID 和签名密钥。请使用与服务端匹配的值替换下方占位符。

在仓库的上一级目录创建 `dart_defines.json`，与 `AnimeFlow` 文件夹并列，避免把密钥提交到仓库。下文命令均在仓库根目录执行。

```json
{
  "ANIME_FLOW_APP_ID": "your_app_id",
  "ANIME_FLOW_SECRET": "your_secret"
}
```

## 启动调试

```bash
flutter devices
flutter run --dart-define-from-file=../dart_defines.json
```

连接多台设备时，使用 `-d` 指定 `flutter devices` 列出的设备 ID。例如，在 Windows 桌面运行可以使用以下命令。

```bash
flutter run -d windows --dart-define-from-file=../dart_defines.json
```

- **IntelliJ IDEA / Android Studio** 中，打开 **Edit Configurations…**，选择 Flutter 运行配置，在 **Additional run args** 填入 `--dart-define-from-file=../dart_defines.json`。
- **临时调试** 也可以直接传参，示例为 `flutter run --dart-define=ANIME_FLOW_APP_ID=your_app_id --dart-define=ANIME_FLOW_SECRET=your_secret`。

修改编译期变量后，请停止应用并重新运行。热重载和热重启都不会重新读取这些值。

### 联调本地服务端

1. 启动 [AnimeFlow Service](https://github.com/openAnimeFlow/AnimeFlow_Service)，核对服务端 `.env` 与客户端配置中的应用 ID 和密钥。
2. 在 [api_path.dart](../lib/core/network/api_path.dart) 中将 `AnimeFlowApi.animeFlowApi` 临时指向设备能访问的服务地址。当前[网络客户端](../lib/core/network/core/dio_factory.dart)使用这个常量，仅修改 `animeFlowApiDev` 不会切换地址。
3. 以服务端监听 `1024` 端口为例，同机桌面端可用 `http://127.0.0.1:1024`，Android Studio 模拟器可用 `http://10.0.2.2:1024`。真机请使用可访问的局域网地址。
4. 重新运行客户端。提交代码或构建发布包前，恢复原来的服务地址。

### 按需生成代码

仓库已包含生成文件。修改 Riverpod、go_router 或 Hive 等注解声明后，执行以下命令并检查生成文件的变化。

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 构建发布包

在对应的构建环境中选择一条命令执行。Android 按 CPU 架构拆分 APK，iOS 签名构建需先在 Xcode 中配置签名。

```bash
flutter build apk --split-per-abi --release --dart-define-from-file=../dart_defines.json
flutter build windows --release --dart-define-from-file=../dart_defines.json
flutter build macos --release --dart-define-from-file=../dart_defines.json
flutter build linux --release --dart-define-from-file=../dart_defines.json
flutter build ios --release --dart-define-from-file=../dart_defines.json
```

| 平台 | 常见输出目录 |
| --- | --- |
| Android | `build/app/outputs/flutter-apk/` |
| Windows x64 | `build/windows/x64/runner/Release/` |
| macOS | `build/macos/Build/Products/Release/` |
| Linux x64 | `build/linux/x64/release/bundle/` |
| iOS | `build/ios/iphoneos/` |
