import SwiftUI
import WidgetKit
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

struct ClockEntry: TimelineEntry {
    let date: Date
    let preferences: ClockPreferences
}

/// Minute-aligned timeline. Home Screen widgets refresh on minute boundaries (one
/// entry per minute for the next hour, then `.atEnd` asks for a fresh timeline).
/// Seconds are driven by the system's timer text inside the view, so they keep
/// advancing without a timeline refresh.
struct ClockTimelineProvider: AppIntentTimelineProvider {
    typealias Entry = ClockEntry
    typealias Intent = ClockWidgetConfigurationIntent

    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: Date(), preferences: .standard)
    }

    func snapshot(for configuration: ClockWidgetConfigurationIntent, in context: Context) async -> ClockEntry {
        ClockEntry(date: Date(), preferences: resolvedPreferences(for: configuration, family: context.family))
    }

    func timeline(for configuration: ClockWidgetConfigurationIntent, in context: Context) async -> Timeline<ClockEntry> {
        let preferences = resolvedPreferences(for: configuration, family: context.family)
        let now = Date()
        let calendar = Calendar.current
        let minuteStart = calendar.dateInterval(of: .minute, for: now)?.start ?? now
        let nextBoundary = calendar.date(byAdding: .minute, value: 1, to: minuteStart) ?? now.addingTimeInterval(60)

        var entries: [ClockEntry] = [ClockEntry(date: now, preferences: preferences)]
        for minute in 0..<60 {
            let date = calendar.date(byAdding: .minute, value: minute, to: nextBoundary) ?? nextBoundary
            entries.append(ClockEntry(date: date, preferences: preferences))
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    /// Resolves the appearance the widget should draw: the app's current look, a
    /// curated preset, or a saved style, layered over the current timing settings.
    private func resolvedPreferences(for configuration: ClockWidgetConfigurationIntent, family: WidgetFamily) -> ClockPreferences {
        var preferences = ClockStore.loadSharedPreferences()
        if let style = configuration.style, style.id != "current" {
            if style.id.hasPrefix("preset:"),
               let preset = ClockPreset.preset(id: String(style.id.dropFirst("preset:".count))) {
                preset.apply(to: &preferences)
            } else if style.id.hasPrefix("style:"),
                      let saved = preferences.savedStyles.first(where: { $0.id == String(style.id.dropFirst("style:".count)) }) {
                saved.apply(to: &preferences)
            }
        }
        // Widgets draw the time with a system-updated timer text, so the face keeps
        // ticking seconds while the app is suspended. Timeline entries are still
        // minute-aligned: they refresh the date line, the static no-seconds time and
        // the chosen backdrop's appearance.
        preferences.clockOpacity = 1
        return preferences
    }
}
