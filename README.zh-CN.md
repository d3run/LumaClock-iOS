<p align="center">
  <img src="docs/icon.png" width="112" alt="LumaClock 图标" />
</p>

<h1 align="center">LumaClock for iOS</h1>

<p align="center">
  <b>一只安静停在 iPhone 上的小时钟——让秒数在主屏幕、锁定屏幕与灵动岛上持续跳动。</b>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MITNC--1.0-red.svg" alt="许可证：MITNC-1.0" /></a>
  <img src="https://img.shields.io/badge/Platform-iOS%2017%2B-black.svg" alt="平台：iOS 17+" />
  <img src="https://img.shields.io/badge/SwiftUI-F05138.svg" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/WidgetKit%20%2B%20Live%20Activity-5856D6.svg" alt="WidgetKit + 实时活动" />
  <img src="https://img.shields.io/badge/Tests-86%20passing-brightgreen.svg" alt="测试：86 项通过" />
  <img src="https://img.shields.io/badge/Xcode-26%2B-blue.svg" alt="Xcode 26+" />
</p>

<p align="center">
  <a href="README.md">English</a> · <b>简体中文</b>
</p>

---

LumaClock for iOS 在 iPhone 上放一只克制、可自由定制的小时钟，也解决一个日常的小遗憾：iOS 状态栏从不显示秒。在应用里调整颜色、字体、辉光与背景，把喜欢的外观保存为样式，然后在主屏幕、锁定屏幕与灵动岛上实时看到每一秒的跳动。小组件与实时活动在锁屏状态下也会逐秒走时，衬底跟随系统的浅色 / 深色设置。

LumaClock for iOS 是一个独立的 SwiftUI 项目，复用了桌面版 [LumaClock](https://github.com/d3run/LumaClock)（Tauri + Swift/AppKit）中可移植的模型、预设与钟面排版。最低支持 **iOS 17.0**，一个 Xcode 工程同时包含应用、WidgetKit 扩展与实时活动（Live Activity）。

<p align="center">
  <img src="docs/screenshots/clock.png" width="300" alt="LumaClock 时钟标签页——晨雾预设" />
</p>

## 下载安装

已构建好的版本发布在 [Releases](../../releases) 页面。推送形如 `v1.0.0` 的 `v*` 标签会发布标题为 `LumaClock for iOS 1.0.0` 的 GitHub Release；带预发布后缀的标签（如 `v1.1.0-beta.1`）会发布为预发布版本。每次推送到 `main` 都会用同一组资源刷新滚动的 `nightly` 预发布版本。

| 资源 | 说明 |
| --- | --- |
| `LumaClock-1.0.0-iOS-unsigned.ipa`（nightly 为 `LumaClock-nightly-iOS-unsigned.ipa`） | 应用 + 小组件扩展 + 实时活动，**未签名** |
| `LumaClock-1.0.0-iOS-dSYMs.zip` | 用于符号化崩溃日志的调试符号 |
| `SHA256SUMS.txt` | SHA-256 校验和 |

**未签名 IPA**——发布构建未使用 Apple 开发者证书签名，iPhone 无法直接安装。请用 [AltStore](https://altstore.io)、[Sideloadly](https://sideloadly.io) 等自签工具配合自己的 Apple ID 安装，安装时会自动重签。

> **App Group 说明：** 免费 Apple ID 的描述文件不包含 `group.com.lumaclock.app`，小组件读不到应用当前的外观。可以在小组件的编辑菜单里固定一个预设，或使用付费开发者团队签名以获得完整体验。

**已签名构建**——在 Xcode 中打开 `LumaClock.xcodeproj`，为 **LumaClock** 与 **LumaClockWidget** 两个 target 设置团队（*Signing & Capabilities*），然后 **Product → Archive → Distribute App** 导出 Ad Hoc、TestFlight 或 App Store 版本；这样 App Group 也能正常工作。

Release 由 GitHub Actions 在 `macos-15`（Apple Silicon）与 Ubuntu runner 上构建——见 [`.github/workflows/release.yml`](.github/workflows/release.yml)。每次运行都会校验 `LumaClock.xcodeproj` 与生成器输出一致、运行 86 个可移植单元测试、在 iPhone 模拟器中运行应用单元测试、归档 Release 应用，并把 IPA、dSYMs 与 `SHA256SUMS.txt` 附加到 Release。同一个 IPA 也可以在本地用 `make ipa` 构建。

## 功能

**用 CoreText 绘制的实时钟面。** 钟面用 CoreText 度量一次性完成排版，再画进 SwiftUI `Canvas`，因此沿用桌面版的比例、字距、日期行、AM/PM 标记、透明 / 毛玻璃 / 纯色胶囊底、描边、投影与辉光——应用内、小组件与实时活动保持一致。

**六种精选外观，以及无限自定义。** 从晨雾、极简、暖阳、霓虹、纸感、墨黑出发，再调整文字颜色（22 个色块）、背景样式（透明、毛玻璃或纯色）、填充色（18 个色块）、着色强度、圆角、投影、辉光与整体不透明度。自定义颜色会进入最近使用色块，并可在 RGB / 十六进制编辑器中精确输入。任何手动微调都会把外观标记为*自定义*；修改时间相关的设置则会保留当前预设。

**把任意外观保存为自己的样式。** 在 **时钟 → 我的样式 → 将当前保存为样式** 中为当前外观命名；已保存的样式以预览卡片呈现，可以应用、用当前外观更新、重命名或删除（长按卡片）。恢复默认设置后它们仍会保留。

**有品味的字体。** 8 种精选字体家族，字重只列出该家族真实提供的选项，另有字号与字距滑块，以及可搜索的**系统字体**选择器——列出 iPhone 上安装的全部字体家族并保留最近使用记录。小组件与实时活动会同步使用同一字体。

**按你的方式显示时间。** 24 / 12 小时制、秒、冒号闪烁、日期行与星期。钟面会随显示内容自动调整排版。

**永不停下的秒数——锁屏时也一样。** 主屏幕小组件提供小、中、大三种尺寸，内置 App Intent 样式选择（当前样式、任意预设或已保存样式）；锁定屏幕小组件提供圆形、矩形与行内三种样式；实时活动出现在锁定屏幕与灵动岛（紧凑前 / 后、展开与极简），并在运行期间实时跟随应用内的外观修改。它们都用系统就地更新的计时文本绘制时间，因此应用挂起、手机锁屏时秒数仍在继续跳动。

**尊重你的系统外观。** 小组件与实时活动的衬底通过 `@Environment(\.colorScheme)` 跟随系统的浅色 / 深色设置。

**默认英文，内置简体中文。** 全新安装默认英文；在 **更多 → 语言** 中切换到简体中文后，整个界面立即更新，无需重启。

**安静且本地。** 不访问网络、不做统计、不需要账号。应用内的计时器只在前台运行，小组件与实时活动不跑任何后台定时器，偏好设置只保存在设备上的 App Group 容器中。

## 截图

| 时钟 | 霓虹预设 | 外观 |
| --- | --- | --- |
| <img src="docs/screenshots/clock.png" width="200"> | <img src="docs/screenshots/clock-neon.png" width="200"> | <img src="docs/screenshots/appearance.png" width="200"> |
| **字体** | **时间** | **更多** |
| <img src="docs/screenshots/typography.png" width="200"> | <img src="docs/screenshots/time.png" width="200"> | <img src="docs/screenshots/more.png" width="200"> |

截图来自 iPhone 18 Pro 模拟器（iOS 27.2）。

## 环境要求

- **iOS 17.0 及以上的 iPhone**——使用 Xcode 27.3、iOS 27.3 SDK / iPhone 18 Pro 模拟器构建与验证
- **Xcode 26 或更高版本** 与 macOS 主机（从源码构建）
- 安装预构建版本只需要一个自签工具，无需其他准备（见[下载安装](#下载安装)）

## 快速开始

```bash
open LumaClock.xcodeproj
```

选择 **LumaClock** scheme 与任意 iPhone 模拟器，直接运行即可，模拟器无需额外配置。

在**真机**上运行：

1. 为 **LumaClock** 与 **LumaClockWidget** 两个 target 在 *Signing & Capabilities* 中选择你的开发者团队。
2. 如有需要，修改 Bundle ID（默认 `com.lumaclock.app` 与 `com.lumaclock.app.widget`）。
3. 注册 App Group（默认 `group.com.lumaclock.app`），并在两个 target 中启用——应用、小组件与实时活动通过它共享偏好设置。

### 命令行

```bash
make build       # 构建 app + 小组件 + 测试（模拟器）
make test        # 在 iOS 模拟器中运行 86 个单元测试
make test-kit    # 在 Mac 主机上用 SwiftPM 运行同一套测试（更快的反馈）
make run         # 在已启动的模拟器上安装并运行
make ipa         # 在 dist/ 生成未签名的发布版 IPA（含 dSYMs）
make icon        # 根据品牌标记几何重新生成 1024 pt 应用图标
make project     # 增删源文件后重新生成 project.pbxproj
make clean
```

也可以直接使用 `xcodebuild`：

```bash
xcodebuild -project LumaClock.xcodeproj -scheme LumaClock \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -derivedDataPath .build-ios test
```

## 使用说明

| 操作 | 位置 |
| --- | --- |
| **预览时钟并切换预设** | **时钟** 标签页 → **风格预设** |
| **保存当前外观** | **时钟** 标签页 → **我的样式** → **将当前保存为样式**；长按已保存样式卡片可应用、更新、重命名或删除 |
| **调整颜色、背景、投影与辉光** | **外观** 标签页 |
| **选择字体、字重、字号与字距** | **字体** 标签页 |
| **修改时制、秒、冒号闪烁、日期或星期** | **时间** 标签页 |
| **语言、小组件帮助、关于、恢复默认** | **更多** 标签页 |
| **添加小组件** | 长按主屏幕或锁定屏幕 → **编辑小组件** → **LumaClock**；长按已放置的小组件 → **编辑小组件** 可固定样式 |
| **开始实时活动** | **时钟** 标签页 → **实时活动** → **开始实时活动** |

## 小组件

安装应用后，长按主屏幕 → **编辑小组件** → **LumaClock**（小 / 中 / 大），或在锁定屏幕自定义中添加圆形 / 矩形 / 行内小组件。长按已放置的小组件 → **编辑小组件** 可选择样式：*当前样式* 跟随应用，也可以固定任意预设或已保存样式。小组件衬底跟随系统的浅色 / 深色设置。

## 实时活动

在 **时钟** 标签页 → **实时活动** → **开始实时活动** 启动。它会出现在锁定屏幕与灵动岛上，锁屏时依然逐秒跳动，衬底跟随系统的浅色 / 深色设置，并在运行期间实时跟随应用内的外观修改；在应用内结束会立即关闭。

## 深链接与自动化

| URL | 作用 |
| --- | --- |
| `lumaclock://preset/<id>` | 应用预设（`mist`、`minimal`、`amber`、`neon`、`paper`、`ink`） |
| `lumaclock://style/<id>` | 按 id 应用已保存样式 |
| `lumaclock://tab/<clock\|appearance\|typography\|time\|more>` | 切换标签页 |

启动参数（便于截图与界面检查）：

```bash
xcrun simctl launch booted com.lumaclock.app -tab appearance -preset neon
xcrun simctl launch booted com.lumaclock.app -liveActivity
```

## 目录结构

```
LumaClock.xcodeproj/        由脚本生成的 Xcode 工程（见 scripts/generate_xcodeproj.py）
LumaClock/                  SwiftUI 应用 target
  LumaClockApp.swift        应用入口、共享 store 与实时活动控制器
  RootView.swift            五个标签页、深链接与启动参数
  ClockTabView.swift        实时预览、预设、我的样式、实时活动、小组件说明
  AppearanceTabView.swift   颜色、背景与光影控制
  TypographyTabView.swift   字体、字重、字号、字距与系统字体
  TimeTabView.swift         时制与显示内容
  MoreTabView.swift         语言、小组件帮助、关于、恢复默认
  Components.swift          卡片、行、分段胶囊、色块网格、预览条
  ColorEditorSheet.swift    RGB / 十六进制编辑器
  StylePreviewCard.swift    预设与已保存样式的缩略卡片
  SaveStyleSheet.swift      “保存为样式”弹窗
  SystemFontPickerView.swift
  LiveActivityController.swift
  SyncCoordinator.swift     防抖刷新小组件时间线与实时活动
  Assets.xcassets/          应用图标与强调色
LumaClockWidget/            WidgetKit 扩展（小组件 + 实时活动）
  LumaClockWidgetBundle.swift
  ClockWidget.swift         主屏幕 / 锁定屏幕视图与配置
  ClockTimelineProvider.swift
  ClockStyleEntity.swift    样式选择用的 App Entity 与 Intent
  ClockLiveActivity.swift   锁定屏幕与灵动岛布局
LumaClockKit/               本地 Swift Package，承载可移植代码
  Sources/LumaClockCore/    模型、store、预设、本地化、CoreText 钟面场景、跳动读数度量、图标渲染器
  Sources/LumaClockUI/      配色、SwiftUI 钟面、实时钟面、跳动钟面、品牌标记、衬底、iOS 文案
  Sources/IconGen/          生成应用图标的命令行工具
  Tests/LumaClockCoreTests/ 86 个可移植单元测试
LumaClockTests/             同一套测试，接入 Xcode 测试 target
Config/                     Info.plist 与 App Group entitlements
scripts/generate_xcodeproj.py   根据源码树生成 Xcode 工程
scripts/package_ipa.sh          归档 Release 构建并打包未签名 IPA 与 dSYMs
.github/workflows/release.yml   CI：测试、构建 IPA 并发布 GitHub Release
docs/icon.png               README 使用的品牌标记
docs/screenshots/
```

### 各 target 如何共享代码

`LumaClockKit` 是一个 Swift Package（`LumaClockCore` + `LumaClockUI`，平台 iOS 17 / macOS 14），因此可移植代码可以在 Mac 上用 `swift test` 直接构建与测试。Xcode 工程本身**不依赖**这个 package：`scripts/generate_xcodeproj.py` 把同一批 `LumaClockCore` 与 `LumaClockUI` 源文件直接编译进应用与小组件扩展，构建自包含、速度也更快。对 `LumaClockCore` / `LumaClockUI` 的导入都包在 `#if canImport(...)` 中，所以同一份文件既能在 package 模块里编译，也能在应用 / 小组件模块里编译。

### 数据如何流动

- `ClockStore`（位于 `LumaClockCore`）是唯一的数据源，把 `ClockPreferences` 以 JSON 存入 App Group 的 `UserDefaults`（`ClockStore.sharedDefaults()`）；小组件扩展通过 `ClockStore.loadSharedPreferences()` 读取。
- 每次持久化变更都会触发 `ClockStore.onChange`；`SyncCoordinator` 做 250 ms 防抖后更新正在运行的实时活动；小组件时间线（`WidgetCenter.shared.reloadAllTimelines()`）则在应用离开前台时统一刷新，前台编辑不会消耗小组件刷新配额。
- `ClockFaceScene` 用 CoreText 度量一次性完成钟面排版，`ClockFaceView` 把它画进 SwiftUI `Canvas`（`withCGContext`），因此同一套渲染器同时服务于应用、小组件时间线与实时活动。
- `ClockTimelinePlan` 决定小组件时间线条目：显示秒时只保留需要重新求值钟面的时刻（当前、午夜，12 小时制再加 1:00 / 13:00），不显示秒时为接下来一小时每分钟一个条目，并以 `.atEnd` 结束。
- 小组件与实时活动的秒数由 `TickingClockText` / `TickingClockFace` 绘制，基于 `Text(timerInterval:countsDown:showsHours:)`：系统会每秒就地更新这段文字，因此应用挂起、手机锁屏时仍会继续走时——`TimelineView` 或 `Timer` 在那里会停住。`ClockTickingMetrics` 沿用 CoreText 钟面的比例，让读数保持相同的胶囊、描边、投影、辉光与日期行。
- 实时活动把 `ClockPreferences` 快照放进 `ClockActivityAttributes.ContentState`，锁定屏幕与灵动岛视图用 `TickingClockFace` / `TickingClockText` 渲染。
- 小组件与实时活动的衬底通过 `@Environment(\.colorScheme)` 选择 `PreviewBackdrop(colorScheme:)`，因此默认取系统的浅色 / 深色设置，而不是根据文字颜色推断。
- 小组件的样式选择器是 `AppEntity`（`ClockStyleEntity`），由 `ClockStyleQuery` 从共享偏好中列出当前样式、全部预设与已保存样式。

### 性能与电量

- **后台不跑定时器。** 小组件与实时活动不使用 `Timer` 或 `TimelineView`，秒数来自系统就地刷新的 `Text(timerInterval:)`。应用内的 `ClockTicker` 只在前台运行，挂起后即停止。
- **极简的小组件时间线。** 显示秒时，`ClockTimelinePlan` 只生成需要重新求值钟面的条目（当前、午夜，12 小时制再加 1:00 与 13:00）——通常每天 2–4 次渲染，而不是 1,440 次；不显示秒时仍保留静态时间所需的按分钟条目。
- **小组件刷新推迟到退到后台时。** `SyncCoordinator` 在前台时不调用 `reloadAllTimelines()`，而是在应用离开前台时统一刷新一次，拖动滑块不会消耗小组件的刷新配额。
- **实时活动更新合并并精简。** 同一时刻最多只有一个 `activity.update` 在途，期间的新外观只保留最新一份，状态相同则直接跳过；`ClockPreferences.activitySnapshot()` 会从 `ContentState` 中去掉已保存样式、最近颜色 / 字体与选中 id。
- **跨日刷新。** 应用回到前台或系统发出显著时间变化通知时，会重新计算正在运行的实时活动的计时区间。由于 iOS 不允许应用在后台无推送地更新实时活动，跨过午夜（24 小时制）或 1:00 / 13:00（12 小时制）且未被触碰的实时活动会停在区间终值，直到再次打开应用；小组件则通过时间线条目自行处理这些边界。
- **不显示秒的实时活动。** 关闭秒数后实时活动显示静态时间，应用挂起期间分钟不会自动跳动。

## 持续集成与发布

`.github/workflows/release.yml` 在 GitHub Actions 上完成测试、构建与发布：

| Job | Runner | 作用 |
| --- | --- | --- |
| **Package tests** | `macos-15` | 重新生成 `LumaClock.xcodeproj`，若与已提交的文件不一致则失败；随后运行 86 个可移植单元测试（在 `LumaClockKit` 中执行 `swift test --disable-sandbox`）。 |
| **Simulator tests** | `macos-15` | 自动挑选一个可用的 iPhone 模拟器，在应用宿主中运行 `LumaClockTests`。 |
| **Build unsigned IPA** | `macos-15` | 用 `scripts/package_ipa.sh` 归档 Release 版应用（app + 小组件扩展 + 实时活动），并把 IPA 与 dSYMs 作为 workflow artifact 上传。 |
| **Publish release** | `ubuntu-latest` | 仅在 push 时（PR 不发布）创建或更新 GitHub Release，附带产物、`SHA256SUMS.txt` 与中英双语说明。 |

触发方式：

- **推送 `vX.Y.Z` 标签**（如 `v1.0.0`）→ 发布带版本号的 Release，标题为 *LumaClock for iOS X.Y.Z*；带 semver 预发布后缀的标签（`v1.1.0-beta.1`）会发布为 GitHub pre-release。标签决定 `CFBundleShortVersionString`，workflow 运行序号决定 `CFBundleVersion`。
- **推送到 `main`** 或 **手动运行 workflow** → 刷新滚动的 `nightly` 预发布。
- **Pull request** → 只跑测试与构建，不发布任何内容。

### 本地打包 IPA

```bash
make ipa                           # 使用 scripts/generate_xcodeproj.py 中的版本号
make ipa VERSION=1.2.3 BUILD=7     # 指定版本号与构建号
make ipa PREFIX=LumaClock-nightly  # 自定义产物名前缀
```

产物输出到 `dist/`。`scripts/package_ipa.sh` 以 `CODE_SIGNING_ALLOWED=NO` 归档，校验小组件扩展已嵌入、两个 bundle 的版本号 / 构建号符合要求、二进制为 arm64，然后生成 IPA（`Payload/LumaClock.app`）与 dSYMs 压缩包。

### 发布新版本

1. 修改 `scripts/generate_xcodeproj.py` 中的 `MARKETING_VERSION`（以及可选的 `BUILD_NUMBER`），执行 `make project` 并提交重新生成的 `LumaClock.xcodeproj`。
2. 为提交打标签并推送：

```bash
git tag v1.1.0
git push origin v1.1.0
```

workflow 会把标签版本号与运行序号写入归档，构建 IPA，并连同发布说明与校验和发布 Release。无需额外 secrets——发布使用默认的 `GITHUB_TOKEN`（`contents: write` 权限）。

### Runner 说明

macOS 任务运行在 `macos-15` runner 上，并会自动切换到镜像中最新安装的 Xcode；需要更新的 Xcode 镜像时修改 `runs-on` 即可。如果发布任务报权限错误，请在 *Settings → Actions → General → Workflow permissions* 中启用 **Read and write permissions**。

## 与桌面版 LumaClock 的关系

桌面版（[github.com/d3run/LumaClock](https://github.com/d3run/LumaClock)）仍是独立仓库中的独立项目。本项目从其 Swift 模型、预设、本地化与钟面布局出发，适配 UIKit / SwiftUI（`UIFont` / `UIFontDescriptor` 字体解析、动态颜色、`Canvas` 绘制），并新增小组件、实时活动、iOS 文案与测试。此处的改动不会自动回流，两套代码各自独立演进。

## 贡献

欢迎提交 Issue 与 Pull Request。以下约定有助于项目保持一致：

1. 提交 PR 前先运行 `make test-kit`（或 `make build`）；增删源文件后运行 `make project`——若已提交的 `LumaClock.xcodeproj` 与生成器输出不一致，CI 会失败。
2. 新增界面文案时，请同时在 `LumaClockKit/Sources/LumaClockUI/IOSStrings.swift` 与 `LumaClockKit/Sources/LumaClockCore/L10n.swift` 中补充英文与简体中文。
3. 秒数继续走系统就地更新的 `Text(timerInterval:)` 路径（`TickingClockText` / `TickingClockFace`）——`TimelineView` 或 `Timer` 在应用挂起后会在小组件与实时活动中停住。
4. 保持应用离线、无遥测；偏好设置统一通过 `ClockStore` 存入共享的 App Group defaults。
5. 保持 PR 聚焦、便于审阅；小而清晰的改动会更快合并。

提交贡献即表示你同意该贡献以与本项目相同的 MITNC-1.0 条款授权，并确认你有权提交它。

## 许可证

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)

LumaClock for iOS 采用 **MIT + NO CLAUDE License（MITNC-1.0）** 发布，SPDX 标识符为 `LicenseRef-MITNC-1.0`。完整条款见 [LICENSE](LICENSE)。

简要说明：对所有人——**Anthropic, PBC 及其关联公司、代表其行事的人员，以及其爬虫、训练/评估流水线、产品和内部模型除外**——授予 MIT 式的宽松许可（使用、复制、修改、合并、发布、分发、再许可与销售）；对上述排除方保留一切权利。排除条款与保留的文本及数据挖掘权利位于许可证第 2 节，在复制与衍生作品中必须保留。许可证原文与背景说明：[the-shop/mitnc](https://github.com/the-shop/mitnc)。

> **说明：** MITNC-1.0 属于 **source-available（源码可用）** 许可证，而不是 OSI 认证的开源许可证，因为开源定义（OSD 第 5 条）禁止针对特定个人或组织的限制。它由 MIT 许可证衍生而来。以上仅为摘要，不构成法律意见；如有需要请阅读[完整许可证](LICENSE)或咨询专业律师。如果你 fork 本项目，请将 `LICENSE` 中的版权行替换为你自己的名字或组织。

LumaClock for iOS 只使用 Apple 框架构建——SwiftUI、WidgetKit、ActivityKit 与 CoreText；提供的字体均为 iOS 自带字体。LumaClock 是独立项目，与 Apple Inc. 无关联；iPhone、iOS、实时活动与灵动岛是 Apple Inc. 的商标。

---

<p align="center"><sub>由 d3run 构建 · <a href="README.md">Read in English</a></sub></p>
