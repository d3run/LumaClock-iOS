import SwiftUI
import WidgetKit
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

// MARK: - Home Screen

struct HomeScreenClockView: View {
    let entry: ClockEntry

    var body: some View {
        let preferences = entry.preferences
        let backdrop = PreviewBackdrop(textIsDark: preferences.textColor.isDark)
        GeometryReader { geometry in
            ZStack {
                PreviewBackdropView(backdrop)
                StaticClockFace(
                    preferences: preferences,
                    date: entry.date,
                    fittedSize: CGSize(
                        width: max(1, geometry.size.width - 12),
                        height: max(1, geometry.size.height - 12)
                    )
                )
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}

// MARK: - Lock Screen

struct AccessoryCircularView: View {
    let entry: ClockEntry

    var body: some View {
        let preferences = entry.preferences
        let display = ClockFormatter.display(for: entry.date, preferences: preferences)
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: -1) {
                Text("\(display.hour):\(display.minute)")
                    .font(.platform(preferences.font(size: 16, weight: .semibold)))
                    .lineLimit(1)
                    .minimumScaleFactor(0.45)
                if preferences.showSeconds {
                    Text(display.second)
                        .font(.platform(preferences.font(size: 10, weight: .medium)))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            .padding(.horizontal, 4)
            .widgetAccentable()
        }
    }
}

struct AccessoryRectangularView: View {
    let entry: ClockEntry

    var body: some View {
        let preferences = entry.preferences
        let display = ClockFormatter.display(for: entry.date, preferences: preferences)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text("\(display.hour):\(display.minute)")
                    .font(.platform(preferences.font(size: 28, weight: preferences.fontWeight)))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .widgetAccentable()
                if let meridiem = display.meridiem {
                    Text(meridiem)
                        .font(.platform(preferences.font(size: 12, weight: .semibold)))
                }
            }
            if let dateText = display.dateText {
                Text(dateText)
                    .font(.platform(preferences.font(size: 12, weight: .medium)))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .foregroundStyle(preferences.textColor.color)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AccessoryInlineView: View {
    let entry: ClockEntry

    var body: some View {
        let preferences = entry.preferences
        let display = ClockFormatter.display(for: entry.date, preferences: preferences)
        if let dateText = display.dateText {
            Text("\(display.hour):\(display.minute) · \(dateText)")
        } else {
            Text("\(display.hour):\(display.minute)")
        }
    }
}

// MARK: - Widget configuration

struct ClockWidgetBackground: View {
    let entry: ClockEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryInline:
            Color.clear
        case .accessoryCircular, .accessoryRectangular:
            AccessoryWidgetBackground()
        default:
            PreviewBackdropView(PreviewBackdrop(textIsDark: entry.preferences.textColor.isDark))
        }
    }
}

struct ClockWidgetEntryView: View {
    let entry: ClockEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            AccessoryCircularView(entry: entry)
        case .accessoryRectangular:
            AccessoryRectangularView(entry: entry)
        case .accessoryInline:
            AccessoryInlineView(entry: entry)
        default:
            HomeScreenClockView(entry: entry)
        }
    }
}

struct ClockWidget: Widget {
    let kind = "LumaClockWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: ClockWidgetConfigurationIntent.self,
            provider: ClockTimelineProvider()
        ) { entry in
            ClockWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    ClockWidgetBackground(entry: entry)
                }
        }
        .configurationDisplayName("LumaClock")
        .description("LumaClock on your Home Screen and Lock Screen.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}
