# LumaClock for iOS

A quiet little clock for your iPhone — tune colors, type and glow, then keep time on your Home Screen, Lock Screen and Dynamic Island.

LumaClock for iOS is a standalone SwiftUI project that reuses the portable models, presets and clock-face layout of the desktop [LumaClock](https://github.com/d3run/LumaClock) app (Tauri + Swift/AppKit). It targets **iOS 17.0+** and ships as one Xcode project containing an app, a WidgetKit extension and a Live Activity.

| Clock | Neon preset | Appearance |
| --- | --- | --- |
| <img src="docs/screenshots/clock.png" width="220"> | <img src="docs/screenshots/clock-neon.png" width="220"> | <img src="docs/screenshots/appearance.png" width="220"> |
| **Typography** | **Time** | **More** |
| <img src="docs/screenshots/typography.png" width="220"> | <img src="docs/screenshots/time.png" width="220"> | <img src="docs/screenshots/more.png" width="220"> |

## Features

- **Live clock face** drawn with CoreText in SwiftUI `Canvas` — the same metrics, kerning, date row, AM/PM marker, glass/solid/transparent pill, drop shadow and glow as the desktop app.
- **Six curated presets** (Mist, Minimal, Amber, Neon, Paper, Ink) plus **saved styles** — name the current look, apply, update, rename or delete it (long-press a style card).
- **Appearance**: 22 text swatches, 18 background swatches, recent custom colors, RGB/hex editor, transparent / glass / solid background, tint strength, corner radius, drop shadow, glow and overall opacity.
- **Typography**: 8 curated families, real available weights per family, size and tracking sliders, plus a searchable **System Fonts** picker with a recent-fonts history.
- **Time**: 24-hour / 12-hour, seconds, blinking colon, date and weekday.
- **Home Screen widgets** in small, medium and large, with an App Intent style picker (current look, any preset, any saved style). Seconds keep ticking every second, even between timeline refreshes.
- **Lock Screen widgets**: circular, rectangular and inline, all ticking every second.
- **Live Activity**: ticking clock on the Lock Screen and in the Dynamic Island (compact leading/trailing, expanded and minimal), styled live from the app's current look, and still ticking while the phone is locked.
- **System appearance**: widget and Live Activity backdrops follow the system light / dark setting.
- **Bilingual UI** — English (default) and Simplified Chinese, switchable at runtime without relaunching.
- **Deep links and automation hooks** for shortcuts, widgets and screenshot scripts.

## Requirements

- Xcode 26 or newer (built and tested with Xcode 27.3, iOS 27.3 SDK / iPhone 18 Pro simulator)
- iOS 17.0+ deployment target
- macOS host

## Getting started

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
make build       # regenerate the project, build app + widget + tests for the simulator
make test        # run the 66 unit tests inside the iOS Simulator
make test-kit    # run the same tests on the Mac host via SwiftPM (fast feedback)
make run         # install and launch on an already-booted simulator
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
scripts/generate_xcodeproj.py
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

## Relationship to desktop LumaClock

The desktop app ([github.com/d3run/LumaClock](https://github.com/d3run/LumaClock)) remains a separate project in its own repository. This iOS project was started from its Swift models, presets, localization and face layout, adapted for UIKit/SwiftUI (fonts via `UIFont` / `UIFontDescriptor`, dynamic colors, `Canvas` rendering) and extended with widgets, a Live Activity, iOS-specific copy and tests. Changes made here do not automatically flow back; the two codebases are independent.

## License

[MIT + NO CLAUDE License (MITNC-1.0)](LICENSE) © 2026 d3run
