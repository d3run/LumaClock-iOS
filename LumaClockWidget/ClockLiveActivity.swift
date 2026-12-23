import ActivityKit
import SwiftUI
import WidgetKit
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// The Live Activity: a ticking clock on the Lock Screen and in the Dynamic Island.
///
/// Everything that moves is a system-updated `Text(timerInterval:)` (see
/// `TickingClockText`), so the seconds keep advancing while the phone is locked and
/// the app is suspended — `TimelineView` timers stop once the app is suspended.
/// The Lock Screen backdrop follows the system light / dark appearance.
struct ClockLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ClockActivityAttributes.self) { context in
            LiveActivityLockScreenView(preferences: context.state.preferences)
                .activityBackgroundTint(Color.clear)
                .activitySystemActionForegroundColor(.primary)
        } dynamicIsland: { context in
            let preferences = context.state.preferences
            let islandColor = Self.islandColor(preferences)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ExpandedTimeView(preferences: preferences, color: islandColor)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ExpandedTrailingView(preferences: preferences, color: islandColor)
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    BrandMarkView(size: 20)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ExpandedBottomView(preferences: preferences, color: islandColor)
                }
            } compactLeading: {
                CompactTimeView(preferences: preferences, color: islandColor)
            } compactTrailing: {
                CompactTrailingView(preferences: preferences, color: islandColor)
            } minimal: {
                MinimalClockView(preferences: preferences, color: islandColor)
            }
            .widgetURL(URL(string: "lumaclock://tab/clock"))
            .keylineTint(islandColor)
        }
    }

    /// Dark text colors (such as the Ink preset) would vanish on the island's black
    /// background, so the island falls back to white for them.
    static func islandColor(_ preferences: ClockPreferences) -> Color {
        preferences.textColor.isDark ? .white : preferences.textColor.color
    }
}

// MARK: - Lock Screen

struct LiveActivityLockScreenView: View {
    let preferences: ClockPreferences
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            PreviewBackdropView(PreviewBackdrop(colorScheme: colorScheme))
            TickingClockFace(preferences: preferences, referenceDate: Date())
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 168)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

// MARK: - Dynamic Island

private struct ExpandedTimeView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TickingClockText(preferences: preferences, referenceDate: Date(), fontSize: 26, tint: color)
            .minimumScaleFactor(0.5)
    }
}

private struct ExpandedTrailingView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        let display = ClockFormatter.display(for: Date(), preferences: preferences)
        VStack(alignment: .trailing, spacing: 2) {
            if let dateText = display.dateText {
                Text(dateText)
                    .font(.platform(preferences.font(size: 11, weight: .medium)))
                    .foregroundStyle(color.opacity(0.75))
                    .lineLimit(1)
            }
        }
    }
}

private struct ExpandedBottomView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        let display = ClockFormatter.display(for: Date(), preferences: preferences)
        HStack(spacing: 6) {
            BrandMarkView(size: 16)
            Text(display.dateText ?? "LumaClock")
                .font(.platform(preferences.font(size: 12, weight: .medium)))
                .foregroundStyle(color.opacity(0.8))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
    }
}

private struct CompactTimeView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TickingClockText(preferences: preferences, referenceDate: Date(), fontSize: 15, tint: color)
            .minimumScaleFactor(0.5)
    }
}

private struct CompactTrailingView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        BrandMarkView(size: 16)
    }
}

private struct MinimalClockView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TickingClockText(
            preferences: preferences,
            referenceDate: Date(),
            fontSize: 12,
            tint: color,
            showsMeridiem: false
        )
        .minimumScaleFactor(0.4)
    }
}
