import ActivityKit
import SwiftUI
import WidgetKit
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// The Live Activity: a ticking face on the Lock Screen and a compact clock in the
/// Dynamic Island, both styled from the preferences snapshot carried in ContentState.
struct ClockLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ClockActivityAttributes.self) { context in
            LiveActivityLockScreenView(preferences: context.state.preferences)
                .activityBackgroundTint(Color.black)
                .activitySystemActionForegroundColor(.white)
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

    var body: some View {
        let backdrop = PreviewBackdrop(textIsDark: preferences.textColor.isDark)
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let display = ClockFormatter.display(for: timeline.date, preferences: preferences)
            let dimmed = preferences.blinkColon && (Int(floor(timeline.date.timeIntervalSince1970)) % 2 == 1)
            ZStack {
                PreviewBackdropView(backdrop)
                ClockFaceView(
                    preferences: preferences,
                    display: display,
                    colonDimmed: dimmed,
                    fittedSize: CGSize(width: 320, height: 128)
                )
                .padding(.horizontal, 12)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 168)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }
}

// MARK: - Dynamic Island

private struct ExpandedTimeView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let display = ClockFormatter.display(for: timeline.date, preferences: preferences)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text("\(display.hour):\(display.minute)")
                    .font(.platform(preferences.font(size: 26, weight: preferences.fontWeight)))
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                if let meridiem = display.meridiem {
                    Text(meridiem)
                        .font(.platform(preferences.font(size: 11, weight: .semibold)))
                }
            }
            .foregroundStyle(color)
        }
    }
}

private struct ExpandedTrailingView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let display = ClockFormatter.display(for: timeline.date, preferences: preferences)
            VStack(alignment: .trailing, spacing: 2) {
                if preferences.showSeconds {
                    Text(display.second)
                        .font(.platform(preferences.font(size: 16, weight: .semibold)))
                        .monospacedDigit()
                        .foregroundStyle(color)
                }
                if let dateText = display.dateText {
                    Text(dateText)
                        .font(.platform(preferences.font(size: 11, weight: .medium)))
                        .foregroundStyle(color.opacity(0.75))
                        .lineLimit(1)
                }
            }
        }
    }
}

private struct ExpandedBottomView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let display = ClockFormatter.display(for: timeline.date, preferences: preferences)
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
}

private struct CompactTimeView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let display = ClockFormatter.display(for: timeline.date, preferences: preferences)
            Text("\(display.hour):\(display.minute)")
                .font(.platform(preferences.font(size: 15, weight: .semibold)))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}

private struct CompactTrailingView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let display = ClockFormatter.display(for: timeline.date, preferences: preferences)
            if preferences.showSeconds {
                Text(display.second)
                    .font(.platform(preferences.font(size: 13, weight: .medium)))
                    .monospacedDigit()
                    .foregroundStyle(color.opacity(0.85))
            } else {
                Image(systemName: "clock")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(color.opacity(0.85))
            }
        }
    }
}

private struct MinimalClockView: View {
    let preferences: ClockPreferences
    let color: Color

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let display = ClockFormatter.display(for: timeline.date, preferences: preferences)
            Text("\(display.hour):\(display.minute)")
                .font(.platform(preferences.font(size: 12, weight: .semibold)))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
        }
    }
}
