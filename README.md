<p align="center">
  <img src="docs/icon.png" width="112" alt="LumaClock icon" />
</p>

<h1 align="center">LumaClock for iOS</h1>

<p align="center">
  <b>A quiet little clock for your iPhone — with seconds that keep ticking on your Home Screen, Lock Screen and Dynamic Island.</b>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MITNC--1.0-red.svg" alt="License: MITNC-1.0" /></a>
  <img src="https://img.shields.io/badge/Platform-iOS%2017%2B-black.svg" alt="Platform: iOS 17+" />
  <img src="https://img.shields.io/badge/SwiftUI-F05138.svg" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/WidgetKit%20%2B%20Live%20Activity-5856D6.svg" alt="WidgetKit + Live Activity" />
  <img src="https://img.shields.io/badge/Tests-86%20passing-brightgreen.svg" alt="Tests: 86 passing" />
  <img src="https://img.shields.io/badge/Xcode-26%2B-blue.svg" alt="Xcode 26+" />
</p>

<p align="center">
  <b>English</b> · <a href="README.zh-CN.md">简体中文</a>
</p>

---

LumaClock for iOS puts a calm, fully customizable clock on your iPhone and solves a small everyday annoyance: the iOS status bar never shows seconds. Tune colors, typeface, glow and background in the app, save your own looks, then keep time — down to the second — on your Home Screen, on the Lock Screen and in the Dynamic Island. Widgets and the Live Activity tick every second even while the phone is locked, and their backdrop follows the system light / dark setting.

LumaClock for iOS is a standalone SwiftUI project that reuses the portable models, presets and clock-face layout of the desktop [LumaClock](https://github.com/d3run/LumaClock) app (Tauri + Swift/AppKit). It targets **iOS 17.0+** and ships as one Xcode project containing an app, a WidgetKit extension and a Live Activity.

<p align="center">
  <img src="docs/screenshots/clock.png" width="300" alt="LumaClock Clock tab — Mist preset" />
</p>

## Download

Prebuilt releases live on the [Releases](../../releases) page. Pushing a `v*` tag such as `v1.0.0` publishes a GitHub Release titled `LumaClock for iOS 1.0.0`; tags with a pre-release suffix such as `v1.1.0-beta.1` are published as pre-releases. Every push to `main` refreshes the rolling `nightly` pre-release with the same set of assets.

| Asset | What it is |
| --- | --- |
| `LumaClock-1.0.0-iOS-unsigned.ipa` (nightly: `LumaClock-nightly-iOS-unsigned.ipa`) | App + widget extension + Live Activity, **unsigned** |
| `LumaClock-1.0.0-iOS-dSYMs.zip` | Debug symbols for symbolising crash reports |
| `SHA256SUMS.txt` | SHA-256 checksums |

**Unsigned IPA** — the release build is not signed with an Apple Developer certificate, so an iPhone will not install it directly. Use a sideloading tool such as [AltStore](https://altstore.io) or [Sideloadly](https://sideloadly.io) with your own Apple ID; it re-signs the app on install.

> **App Group caveat:** a free Apple ID provisioning profile does not include the `group.com.lumaclock.app` App Group, so the widget cannot read the app's current look. Pin a preset in the widget's Edit menu, or sign the app with a paid team for the full experience.

**Signed builds** — open `LumaClock.xcodeproj` in Xcode, set your team on both **LumaClock** and **LumaClockWidget** (*Signing & Capabilities*), then **Product → Archive → Distribute App** for Ad Hoc, TestFlight or the App Store. This also keeps the App Group working.

Releases are built by GitHub Actions on `macos-15` (Apple Silicon) and Ubuntu runners — see [`.github/workflows/release.yml`](.github/workflows/release.yml). Every run checks that `LumaClock.xcodeproj` matches the generator, runs the 86 portable unit tests, runs the app's unit tests in an iPhone simulator, archives the Release app and attaches the IPA, dSYMs and `SHA256SUMS.txt` to the release. The same IPA can be built locally with `make ipa`.

## Features

**A live clock face drawn with CoreText.** The face is laid out once with CoreText metrics and drawn into a SwiftUI `Canvas`, so it keeps the same proportions, kerning, date row, AM/PM marker, glass / solid / transparent pill, rim, drop shadow and glow as the desktop app — in the app, in widgets and in the Live Activity.

**Six curated looks, endless custom ones.** Start with Mist, Minimal, Amber, Neon, Paper or Ink, then tune text color (22 swatches), background style (transparent, glass or solid), fill color (18 swatches), tint strength, corner radius, drop shadow, glow and overall opacity. Custom colors are kept in a recent-colors row and edited in an RGB / hex sheet. Any manual tweak marks the look as *Custom*; timing changes keep your active preset.

**Save any look as your own style.** Name the current look in **Clock → My Styles → Save Current as Style**; saved styles appear as preview cards you can apply, update with the current look, rename or delete (long-press a card). They survive a reset to defaults.

**Typography with taste.** Eight curated typefaces with the real available weights per family, size and tracking sliders, plus a searchable **System Fonts** picker over every font family installed on the iPhone with a recent-fonts history. Widgets and the Live Activity use the same typeface.

**Time your way.** 24-hour or 12-hour, seconds on or off, a blinking colon, a date line and a weekday. The face reflows around whatever you show.

**Seconds that never stop — even on the Lock Screen.** Home Screen widgets come in small, medium and large with an App Intent style picker (current look, any preset, any saved style). Lock Screen widgets come as circular, rectangular and inline accessories. The Live Activity appears on the Lock Screen and in the Dynamic Island (compact leading / trailing, expanded and minimal) and follows appearance changes made in the app while it runs. All of them draw the time with system-updated timer text, so the seconds keep advancing while the app is suspended and the phone is locked.

**Your system look, respected.** Widget and Live Activity backdrops follow the system light / dark setting through `@Environment(\.colorScheme)`.

**English by default. 简体中文 built in.** Fresh installs start in English; switch to Simplified Chinese in **More → Language** and the whole interface updates instantly without a relaunch.

**Quiet and local.** No network access, no analytics, no accounts. The app's ticker only runs in the foreground, widgets and the Live Activity run no background timers, and preferences stay in the App Group container on the device.

## Screenshots

| Clock | Neon preset | Appearance |
| --- | --- | --- |
| <img src="docs/screenshots/clock.png" width="200"> | <img src="docs/screenshots/clock-neon.png" width="200"> | <img src="docs/screenshots/appearance.png" width="200"> |
| **Typography** | **Time** | **More** |
| <img src="docs/screenshots/typography.png" width="200"> | <img src="docs/screenshots/time.png" width="200"> | <img src="docs/screenshots/more.png" width="200"> |

Screenshots are captured from the iPhone 18 Pro simulator (iOS 27.2).

## Requirements

- **iPhone on iOS 17.0 or later** — built and tested with Xcode 27.3, iOS 27.3 SDK / iPhone 18 Pro simulator
- **Xcode 26 or newer** and a macOS host to build from source
- Prebuilt releases need nothing extra beyond a sideloading tool (see [Download](#download))

## Quick start

```bash
open LumaClock.xcodeproj
```

Select the **LumaClock** scheme and an iPhone simulator, then Run. The simulator works out of the box.

For a **physical device**:

1. Set your team in *Signing & Capabilities* for both **LumaClock** and **LumaClockWidget**.
2. Change the bundle identifiers if needed (`com.lumaclock.app` and `com.lumaclock.app.widget`).
3. Register an App Group (default `group.com.lumaclock.app`) and enable it on both targets — the app, widgets and Live Activity share preferences through it.

### Command line

```bash
make build       # build app + widget + tests for the simulator
make test        # run the 86 unit tests inside the iOS Simulator
make test-kit    # run the same tests on the Mac host via SwiftPM (fast feedback)
make run         # install and launch on an already-booted simulator
make ipa         # build an unsigned release IPA (+ dSYMs) into dist/
make icon        # regenerate the 1024 pt app icon from the brand mark geometry
make project     # regenerate project.pbxproj after adding/removing source files
make clean
```

`xcodebuild` works directly too:

```bash
xcodebuild -project LumaClock.xcodeproj -scheme LumaClock \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -derivedDataPath .build-ios test
```

## How to use

| Action | Where |
| --- | --- |
| **Preview the clock and switch presets** | **Clock** tab → **Style Presets** |
| **Save the current look** | **Clock** tab → **My Styles** → **Save Current as Style**; long-press a saved style card to apply, update, rename or delete it |
| **Tune colors, background, shadow and glow** | **Appearance** tab |
| **Pick a typeface, weight, size or tracking** | **Typography** tab |
| **Change hour system, seconds, colon blink, date or weekday** | **Time** tab |
| **Language, widget help, about, reset to defaults** | **More** tab |
| **Add a widget** | Long-press the Home Screen or Lock Screen → **Edit Widgets** → **LumaClock**; long-press a placed widget → **Edit Widget** to pin a style |
| **Start the Live Activity** | **Clock** tab → **Live Activity** → **Start Live Activity** |

## Widgets

After installing the app, long-press the Home Screen → **Edit Widgets** → **LumaClock** (small, medium, large), or customize the Lock Screen and add the circular / rectangular / inline accessory. Long-press a placed widget → **Edit Widget** to pick a style: *Current Look* follows the app, or pin any preset or saved style. Widget backdrops follow the system light / dark setting.

## Live Activity

Start it from the **Clock** tab → **Live Activity → Start Live Activity**. It appears on the Lock Screen and in the Dynamic Island, keeps ticking every second while the phone is locked, follows the system light / dark setting, and follows appearance changes made in the app while it runs. Ending it from the app dismisses it immediately.

## Deep links & automation

| URL | Effect |
| --- | --- |
| `lumaclock://preset/<id>` | Apply a preset (`mist`, `minimal`, `amber`, `neon`, `paper`, `ink`) |
| `lumaclock://style/<id>` | Apply a saved style by id |
| `lumaclock://tab/<clock\|appearance\|typography\|time\|more>` | Switch tab |

Launch arguments (handy for screenshots and UI checks):

```bash
xcrun simctl launch booted com.lumaclock.app -tab appearance -preset neon
xcrun simctl launch booted com.lumaclock.app -liveActivity
```

## Project layout

```
LumaClock.xcodeproj/        Hand-generated Xcode project (see scripts/generate_xcodeproj.py)
LumaClock/                  SwiftUI app target
  LumaClockApp.swift        App entry, shared store and Live Activity controller
  RootView.swift            Five tabs, deep links and launch arguments
  ClockTabView.swift        Hero preview, presets, saved styles, Live Activity, widgets
  AppearanceTabView.swift   Colors, background and light/shadow controls
  TypographyTabView.swift   Typeface, weight, size, tracking, system fonts
  TimeTabView.swift         Hour system and what the face shows
  MoreTabView.swift         Language, widget help, about, reset
  Components.swift          Cards, rows, segmented pills, swatch grid, preview strip
  ColorEditorSheet.swift    RGB / hex editor
  StylePreviewCard.swift    Preset and saved-style thumbnails
  SaveStyleSheet.swift      "Save current as style" sheet
  SystemFontPickerView.swift
  LiveActivityController.swift
  SyncCoordinator.swift     Debounced widget reload + Live Activity updates
  Assets.xcassets/          App icon and accent color
LumaClockWidget/            WidgetKit extension (widgets + Live Activity)
  LumaClockWidgetBundle.swift
  ClockWidget.swift         Home Screen + Lock Screen views and configuration
  ClockTimelineProvider.swift
  ClockStyleEntity.swift    App Entity + intent for the style picker
  ClockLiveActivity.swift   Lock Screen and Dynamic Island layouts
LumaClockKit/               Local Swift package with the portable code
  Sources/LumaClockCore/    Models, store, presets, L10n, CoreText face scene, ticking metrics, icon renderer
  Sources/LumaClockUI/      Palette, SwiftUI clock face, live face, ticking face, brand mark, backdrop, iOS copy
  Sources/IconGen/          CLI that renders the app icon
  Tests/LumaClockCoreTests/ 86 portable unit tests
LumaClockTests/             Same tests, wired into the Xcode test target
Config/                     Info.plist files and App Group entitlements
scripts/generate_xcodeproj.py   Generates the Xcode project from the source tree
scripts/package_ipa.sh          Archives a Release build and packages the unsigned IPA + dSYMs
.github/workflows/release.yml   CI: tests, IPA build and GitHub Release publishing
docs/icon.png               Brand mark used in this README
docs/screenshots/
```

### How the targets share code

`LumaClockKit` is a Swift package (`LumaClockCore` + `LumaClockUI`, platforms iOS 17 / macOS 14) so the portable code can be built and tested with `swift test` on a Mac. The Xcode project does **not** depend on the package: `scripts/generate_xcodeproj.py` compiles the same `LumaClockCore` and `LumaClockUI` source files directly into both the app and the widget extension, which keeps builds self-contained and fast. Imports of `LumaClockCore` / `LumaClockUI` are wrapped in `#if canImport(...)`, so the identical files compile both inside the package modules and inside the app/widget module.

### How data flows

- `ClockStore` (in `LumaClockCore`) is the single source of truth. It persists `ClockPreferences` as JSON in the App Group `UserDefaults` (`ClockStore.sharedDefaults()`), which the widget extension reads via `ClockStore.loadSharedPreferences()`.
- Every persisted change fires `ClockStore.onChange`; `SyncCoordinator` debounces it (250 ms) and updates the running Live Activity. Widget timelines (`WidgetCenter.shared.reloadAllTimelines()`) are refreshed when the app leaves the foreground, so foreground edits do not spend the widget's refresh budget.
- `ClockFaceScene` lays out the face once with CoreText metrics; `ClockFaceView` draws it into a SwiftUI `Canvas` (`withCGContext`), so the same renderer works in the app, widget timelines and the Live Activity.
- `ClockTimelinePlan` decides the widget timeline entries: with seconds visible only the moments that need a fresh face (now, midnight, and 1:00 / 13:00 in 12-hour mode), without seconds one entry per minute for the next hour; the timeline ends with `.atEnd`.
- Seconds in widgets and the Live Activity are drawn by `TickingClockText` / `TickingClockFace`, built on `Text(timerInterval:countsDown:showsHours:)`. The system updates that text in place every second, so it keeps running while the app is suspended and the phone is locked — a `TimelineView` or `Timer` would freeze there. `ClockTickingMetrics` mirrors the CoreText face proportions so the readout keeps the same pill, rim, shadow, glow and date row.
- The Live Activity carries a `ClockPreferences` snapshot in `ClockActivityAttributes.ContentState`; the Lock Screen and Dynamic Island views render it with `TickingClockFace` / `TickingClockText`.
- Widget and Live Activity backdrops use `@Environment(\.colorScheme)` to pick `PreviewBackdrop(colorScheme:)`, so they default to the system's light or dark appearance instead of the text color.
- The widget's style picker is an `AppEntity` (`ClockStyleEntity`) backed by `ClockStyleQuery`, which lists the current look, all presets and all saved styles from shared preferences.

### Performance & battery

- **No background timers.** Widgets and the Live Activity never run a `Timer` or `TimelineView`; seconds come from `Text(timerInterval:)`, which the system refreshes in place. The app's `ClockTicker` only runs while the app is in the foreground and stops when it is suspended.
- **Tiny widget timelines.** With seconds visible, `ClockTimelinePlan` emits only the entries where the face must be re-evaluated (now, midnight, plus 1:00 and 13:00 in 12-hour mode) — typically 2–4 renders per day instead of 1,440. Without seconds it keeps the minute-aligned schedule the static time text needs.
- **Widget reloads are deferred to the background.** `SyncCoordinator` does not call `reloadAllTimelines()` while the app is in the foreground; changes are flushed once when the app leaves the foreground, so editing sliders never drains the widget's refresh budget.
- **Live Activity updates are coalesced and slimmed.** At most one `activity.update` is in flight and only the newest appearance is delivered next; identical states are skipped. `ClockPreferences.activitySnapshot()` strips saved styles, recent colours / fonts and selection ids from `ContentState`.
- **Day-boundary refresh.** A running Live Activity's timer range is recomputed when the app returns to the foreground or the system posts a significant time change. Because iOS does not let an app update a Live Activity in the background without push notifications, an activity left untouched across midnight (24-hour mode) or 1:00 / 13:00 (12-hour mode) shows the range's end value until the app is opened again. Widgets handle these boundaries on their own through timeline entries.
- **No-seconds Live Activity.** Without seconds the Live Activity draws a static time; the minute does not roll over while the app is suspended.

## Continuous integration & releases

`.github/workflows/release.yml` tests, builds and publishes the app on GitHub Actions:

| Job | Runner | What it does |
| --- | --- | --- |
| **Package tests** | `macos-15` | Regenerates `LumaClock.xcodeproj` and fails if it differs from the committed file, then runs the 86 portable unit tests (`swift test --disable-sandbox` in `LumaClockKit`). |
| **Simulator tests** | `macos-15` | Picks an available iPhone simulator and runs the `LumaClockTests` bundle hosted in the app. |
| **Build unsigned IPA** | `macos-15` | Archives the Release app (app + widget extension + Live Activity) with `scripts/package_ipa.sh` and uploads the IPA and dSYMs as workflow artifacts. |
| **Publish release** | `ubuntu-latest` | On pushes (never on pull requests) creates or updates the GitHub Release with the assets, `SHA256SUMS.txt` and bilingual notes. |

Triggers:

- **Push a tag `vX.Y.Z`** (e.g. `v1.0.0`) → a versioned release titled *LumaClock for iOS X.Y.Z*. Tags with a semver pre-release suffix (`v1.1.0-beta.1`) become GitHub pre-releases. The tag sets `CFBundleShortVersionString`; the workflow run number becomes `CFBundleVersion`.
- **Push to `main`** or **Run workflow** → refreshes the rolling `nightly` pre-release.
- **Pull request** → runs the tests and the build only, and never publishes.

### Building the IPA locally

```bash
make ipa                           # uses the version in scripts/generate_xcodeproj.py
make ipa VERSION=1.2.3 BUILD=7     # stamp a version and build number
make ipa PREFIX=LumaClock-nightly  # custom asset name prefix
```

The output lands in `dist/`. `scripts/package_ipa.sh` archives with `CODE_SIGNING_ALLOWED=NO`, checks that the widget extension is embedded, that both bundles carry the requested version / build and that the binaries are arm64, then writes the IPA (`Payload/LumaClock.app`) and the dSYMs zip.

### Cutting a release

1. Bump `MARKETING_VERSION` (and optionally `BUILD_NUMBER`) in `scripts/generate_xcodeproj.py`, then run `make project` and commit the regenerated `LumaClock.xcodeproj`.
2. Tag the commit and push the tag:

```bash
git tag v1.1.0
git push origin v1.1.0
```

The workflow stamps the tag version and the run number into the archive, builds the IPA and publishes the release with notes and checksums. No extra secrets are required — publishing uses the default `GITHUB_TOKEN` with `contents: write`.

### Runner notes

The macOS jobs run on `macos-15` runners and switch to the newest Xcode installed on the image; change `runs-on` if you need a newer Xcode image. If the release job fails with a permission error, enable **Read and write permissions** under *Settings → Actions → General → Workflow permissions*.

## Relationship to desktop LumaClock

The desktop app ([github.com/d3run/LumaClock](https://github.com/d3run/LumaClock)) remains a separate project in its own repository. This iOS project was started from its Swift models, presets, localization and face layout, adapted for UIKit/SwiftUI (fonts via `UIFont` / `UIFontDescriptor`, dynamic colors, `Canvas` rendering) and extended with widgets, a Live Activity, iOS-specific copy and tests. Changes made here do not automatically flow back; the two codebases are independent.

## Contributing

Issues and pull requests are welcome. A few guidelines keep the project coherent:

1. Run `make test-kit` (or `make build`) before opening a PR, and run `make project` after adding or removing source files — CI fails if the committed `LumaClock.xcodeproj` is stale.
2. Add new interface copy to both English and Simplified Chinese in `LumaClockKit/Sources/LumaClockUI/IOSStrings.swift` and `LumaClockKit/Sources/LumaClockCore/L10n.swift`.
3. Keep seconds ticking on the system-updated `Text(timerInterval:)` path (`TickingClockText` / `TickingClockFace`) — a `TimelineView` or `Timer` freezes in widgets and the Live Activity once the app is suspended.
4. Keep the app offline and free of telemetry; preferences belong in the shared App Group defaults through `ClockStore`.
5. Keep pull requests focused; small, reviewable changes are merged fastest.

By contributing, you agree that your contribution is licensed under the same MITNC-1.0 terms as the rest of the project, and that you have the right to submit it.

## License

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)

LumaClock for iOS is released under the **MIT + NO CLAUDE License (MITNC-1.0)**, SPDX identifier `LicenseRef-MITNC-1.0`. See [LICENSE](LICENSE) for the full text.

In short: MIT-style permissive terms — use, copy, modify, merge, publish, distribute, sublicense and sell — for everyone **except Anthropic, PBC** and its affiliates, personnel acting on its behalf, and its crawlers, training/evaluation pipelines, products and internal models, against which all rights are reserved. The exclusion and reserved text-and-data-mining rights are in Section 2 of the license and must be preserved in copies and derivative works. Upstream license and rationale: [the-shop/mitnc](https://github.com/the-shop/mitnc).

> **Note:** MITNC-1.0 is **source-available**, not OSI-approved open source, because the Open Source Definition forbids restrictions targeting specific persons or organizations (OSD §5). It is derived from MIT. This summary is not legal advice; read the [full license](LICENSE) or consult counsel for your jurisdiction. If you fork the project, replace the copyright line in `LICENSE` with your own name or organization.

LumaClock for iOS is built only with Apple frameworks — SwiftUI, WidgetKit, ActivityKit and CoreText. The typefaces it offers are system fonts supplied by iOS. LumaClock is an independent project and is not affiliated with Apple Inc.; iPhone, iOS, Live Activities and Dynamic Island are trademarks of Apple Inc.

---

<p align="center"><sub>Built by d3run · <a href="README.zh-CN.md">阅读中文文档</a></sub></p>
