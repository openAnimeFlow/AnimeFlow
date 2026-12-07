---
name: animeflow-architecture
description: 设计、实现、重构或评审 AnimeFlow 整个 lib 目录时使用。确定入口、应用装配、核心能力、共享契约与组件、业务 feature、本地化资源和生成代码的归属，按 Feature First + Clean Architecture 检查跨目录依赖。
---

# AnimeFlow 的 lib 架构

从改动的调用方和职责确定代码归属，再选择模块内部的层。Feature First 让业务能力有明确的所有者；Clean Architecture 约束业务规则与外部实现之间的源码依赖。两者同样适用于跨目录协作。以下路径均相对仓库根目录。

## 先确定所有者

| 位置 | 应承担的职责 | 选择依据 |
| --- | --- | --- |
| `lib/main.dart` | 进程入口、顶层错误捕获、调用 `bootstrap()` | 应用级初始化与对象构造集中到 `app/` |
| `lib/app/` | 启动顺序、根 Widget、全局主题、语言设置、路由实现和组合根 | 只有组装整个应用才能决定的事项归这里。沿用 `bootstrap.dart` 创建的 Riverpod 容器，在现有 bindings 中绑定实现与释放资源 |
| `lib/core/` | 网络传输、缓存、存储、日志、平台适配及多个业务共用的底层能力 | 按能力定位，例如网络连接放在 `core/network/`。复杂子系统可参照 `core/video_source/` 在内部拆分 domain、application 和 infrastructure；简单工具保持单一职责 |
| `lib/shared/` | 复用的界面组件、稳定的数据类型和导航契约 | 按现有 `widgets/`、`models/`、`navigation/` 选择。提取前明确消费者与共同语义，专属某个业务的模型随其所有者维护 |
| `lib/features/` | 用户可识别的业务能力，包含该能力的规则、用例、数据适配和交互 | 一个 feature 可拥有多个页面。已有能力优先扩展原模块。按需要引入内部层次，具体规则见[功能模块架构规范](../../../docs/ARCHITECTURE.md) |
| `lib/l10n/` | ARB 文案、占位符及翻译元数据 | 模板是 `app_zh_Hans.arb`。修改对应语言资源并运行 `flutter gen-l10n`，由 `l10n.yaml` 指定输出到 `lib/app/localization/`。该目录中的 delegate 注册与语言设置仍由应用维护 |
| `lib/hive_registrar.g.dart` 和其他生成物 | 反映源模型、注解或配置 | 改 Hive、Riverpod 或路由声明后，按项目约定运行 `dart run build_runner build --delete-conflicting-outputs`。评审源声明和生成差异，保留已有持久化类型与字段标识的兼容性 |

## 跨目录协作

- **启动与注入**：从 `main.dart` 追到 `app/bootstrap.dart` 的 `ProviderContainer(overrides: ...)`。业务侧定义所需契约，适配器实现契约，由 feature 的 `composition/` 或 `app/composition/` 选定具体实现。按应用、页面或单次任务的生命周期分配资源。
- **核心能力与业务规则**：core 对外提供面向能力的 API，底层实现可使用 Dio、Hive 或平台插件。业务用例通过面向业务的契约访问这些能力，适配器负责类型与错误转换。新增 core 能力保持独立于 feature 内部状态和 app 装配。检查 shared 模型的实际依赖，含 Hive 注解、网络响应或 Widget 的类型不能仅凭目录名进入纯业务层。
- **导航与共享 UI**：feature 页面和共享组件通过 `appNavigatorOf(context)` 调用 `shared/navigation/` 的 `AppNavigator`；由 `app/router/` 实现并在 bootstrap 注入。共享导航参数保持独立于 app 和 feature 实现。共享组件通过数据和回调接入业务，业务页面负责调用用例。
- **feature 内部与公开接口**：Domain 定义纯 Dart 模型、规则和必要契约；Application 依赖领域契约编排用例；Presentation 管理交互、订阅和展示状态；Data 或 Infrastructure 实现领域契约。沿用已有适配层命名。跨 feature 使用所有者维护的小型公开入口，检查 import、条件导入、export 和参数返回类型，防止间接越界或形成依赖环。
- **本地化边界**：Domain 和 Application 返回业务值或失败类型，Presentation 在有界面上下文的位置选择本地化文案。沿用项目本地化访问方式，保持 ARB 键和占位符在各语言间一致。

## 用实际改动检查边界

例如新增“下载目录不可用”的提示，先检查 download 是否已有对应失败类型。文件系统访问留在适配器，下载用例传递业务失败，页面将其映射到 ARB 文案。只有引入了新的外部依赖才需要更改装配。若任务只是调整提示措辞，改对应语言资源并重新生成即可。

维护已有代码时，保留调用行为，在当前改动范围内收敛依赖。评审时沿正常入口追踪到实际实现，并检查 API 是否向内层泄漏 UI、持久化或插件类型。

## 测试文件规范

- 仅在新增或实质性更新重要业务功能时，新增或更新自动化测试。按业务影响判断，例如核心用例、业务状态转换、持久化兼容性或关键失败恢复行为发生变化。
- 优先扩展已有的 `*_test.dart`。需要新建时，放在职责对应的目录，例如 `test/features/<feature>/`、`test/core/` 或 `test/shared/`。覆盖本次改变的业务结果和相关失败分支。
- 小幅更新和保持行为的重构沿用现有验证方式。无需为 UI 新增测试类，包括页面和 Widget 的新增或修改。若 UI 改动同时改变重要业务行为，在对应的业务层补测该行为。

## 验证

修改 Dart 代码后，从仓库根目录运行 `flutter analyze --no-pub --no-fatal-infos`，有相关测试时按影响范围运行。入口、目录归属、公开类型或装配依赖变化时运行：

```sh
dart --packages=tool/architecture_guard/.dart_tool/package_config.json tool/architecture_guard/bin/check.dart
```

缺少包配置时，先在应用根目录运行 `flutter pub get --enforce-lockfile`，并在 `tool/architecture_guard/` 运行 `dart pub get --enforce-lockfile`。修改架构守卫时，从仓库根目录运行与 CI 一致的 `flutter test --no-pub test/architecture --tags architecture`，覆盖完整源码依赖图及守卫的验收用例。

检查失败时从 `build/architecture/report.json` 追踪依赖来源并修复依赖方向。现有守卫主要检查业务与 UI、导航、循环依赖，细粒度分层规则聚焦于 `play` 与 `download/domain`。对整个 `lib/` 仍需人工核对职责归属、公开类型、生成文件的来源与间接依赖。`test/architecture/legacy_dependencies.json` 仅记录经确认的历史依赖，新增越界应在代码中修正。
