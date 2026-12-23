import SwiftUI
import WidgetKit
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

// MARK: - Home Screen

/// Home Screen face: ticking seconds come from the system-updated timer text inside
/// `TickingClockFace`, so the widget keeps counting every second between timeline
/// refreshes. The backdrop follows the system light / dark appearance.
struct HomeScreenClockView: View {
    let entry: ClockEntry

    var body: some View {
        TickingClockFace(preferences: entry.preferences, referenceDate: entry.date)
            .padding(6)
    }
}

// MARK: - Lock Screen

struct AccessoryCircularView: View {
    let entry: ClockEntry

    var body: some View {
        TickingClockText(
            preferences: entry.preferences,
            referenceDate: entry.date,
            fontSize: 15,
            tint: .primary
        )
        .minimumScaleFactor(0.3)
        .padding(.horizontal, 4)
        .widgetAccentable()
    }
}

struct AccessoryRectangularView: View {
    let entry: ClockEntry

    var body: some View {
        let preferences = entry.preferences
        let display = ClockFormatter.display(for: entry.date, preferences: preferences)
        VStack(alignment: .leading, spacing: 0) {
            TickingClockText(
                preferences: preferences,
                referenceDate: entry.date,
                fontSize: 26,
                tint: .primary
            )
            .minimumScaleFactor(0.35)
            .widgetAccentable()
            if let dateText = display.dateText {
                Text(dateText)
                    .font(.platform(preferences.font(size: 12, weight: .medium)))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AccessoryInlineView: View {
    let entry: ClockEntry

    var body: some View {
        let preferences = entry.preferences
        if preferences.showSeconds {
            let timer = Text(
                timerInterval: TickingClockText.timerInterval(
                    for: preferences,
                    referenceDate: entry.date
                ),
                countsDown: false,
                showsHours: true
            )
            if preferences.use24Hour {
                timer
            } else {
                // Timer text has no AM / PM marker; append it for 12-hour mode.
                let hour = Calendar.current.component(.hour, from: entry.date)
                timer + Text(hour < 12 ? " AM" : " PM")
            }
        } else {
            Text(entry.date, style: .time)
                .environment(\.locale, Locale(identifier: preferences.use24Hour ? "en_GB" : "en_US"))
        }
    }
}

// MARK: - Widget configuration

struct ClockWidgetBackground: View {
    let entry: ClockEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        switch family {
        case .accessoryInline:
            Color.clear
        case .accessoryCircular, .accessoryRectangular:
            AccessoryWidgetBackground()
        default:
            PreviewBackdropView(PreviewBackdrop(colorScheme: colorScheme))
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
        let l10n = L10n(ClockStore.loadSharedPreferences().language)
        return AppIntentConfiguration(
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
        .description(l10n.iosWidgetDescription)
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
