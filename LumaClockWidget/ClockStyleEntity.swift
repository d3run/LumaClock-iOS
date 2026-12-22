import AppIntents
import SwiftUI
import WidgetKit
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// A selectable look in the widget's Edit menu: the app's current look, a curated
/// preset, or one of the user's saved styles.
struct ClockStyleEntity: AppEntity, Identifiable, Hashable {
    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Clock Style")
    }
    static var defaultQuery = ClockStyleQuery()

    let id: String
    let name: String
    let detail: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(detail)")
    }
}

struct ClockStyleQuery: EntityQuery {
    private func allEntities() -> [ClockStyleEntity] {
        let preferences = ClockStore.loadSharedPreferences()
        let l10n = L10n(preferences.language)
        var entities: [ClockStyleEntity] = [
            ClockStyleEntity(id: "current", name: l10n.iosWidgetUseCurrent, detail: l10n.custom)
        ]
        for preset in ClockPreset.all {
            entities.append(
                ClockStyleEntity(
                    id: "preset:\(preset.id)",
                    name: preset.name(l10n),
                    detail: preset.blurb(l10n)
                )
            )
        }
        for style in preferences.savedStyles {
            entities.append(
                ClockStyleEntity(
                    id: "style:\(style.id)",
                    name: style.name,
                    detail: style.blurb(l10n)
                )
            )
        }
        return entities
    }

    func entities(for identifiers: [String]) async throws -> [ClockStyleEntity] {
        allEntities().filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [ClockStyleEntity] {
        allEntities()
    }

    func defaultResult() async -> ClockStyleEntity? {
        allEntities().first
    }
}

struct ClockWidgetConfigurationIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "LumaClock" }
    static var description: IntentDescription {
        IntentDescription("Show LumaClock with any style on your Home Screen or Lock Screen.")
    }

    @Parameter(title: "Style")
    var style: ClockStyleEntity?

    init() {}

    init(style: ClockStyleEntity?) {
        self.style = style
    }
}
