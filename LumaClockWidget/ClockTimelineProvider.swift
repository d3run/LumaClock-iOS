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

/// Timeline backed by `ClockTimelinePlan`: with seconds visible the system-updated
/// timer text keeps ticking on its own, so the timeline only holds the few entries
/// where the face must be re-evaluated (now, midnight, and 1:00 / 13:00 in 12-hour
/// mode). Without seconds the static time text needs one entry per minute.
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
        let dates = ClockTimelinePlan.entryDates(from: Date(), preferences: preferences)
        let entries = dates.map { ClockEntry(date: $0, preferences: preferences) }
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
        // ticking seconds while the app is suspended; `ClockTimelinePlan` only adds
        // entries where the face still needs re-evaluating.
        preferences.clockOpacity = 1
        return preferences
    }
}
