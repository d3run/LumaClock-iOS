import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

enum AppTab: Hashable {
    case clock
    case appearance
    case typography
    case time
    case more
}

/// Root tab container. Also owns deep-link handling (`lumaclock://preset/<id>`,
/// `lumaclock://style/<id>`, `lumaclock://tab/<name>`) used by widgets, Shortcuts
/// and automation.
struct RootView: View {
    @EnvironmentObject private var store: ClockStore
    @EnvironmentObject private var liveActivity: LiveActivityController
    @Environment(\.scenePhase) private var scenePhase
    @State private var selection: AppTab = .clock

    var body: some View {
        let l10n = L10n(store.preferences.language)
        TabView(selection: $selection) {
            ClockTabView()
                .tabItem { Label(l10n.tabClock, systemImage: "clock") }
                .tag(AppTab.clock)
            AppearanceTabView()
                .tabItem { Label(l10n.tabAppearance, systemImage: "paintpalette") }
                .tag(AppTab.appearance)
            TypographyTabView()
                .tabItem { Label(l10n.tabTypography, systemImage: "textformat") }
                .tag(AppTab.typography)
            TimeTabView()
                .tabItem { Label(l10n.tabTime, systemImage: "clock.badge") }
                .tag(AppTab.time)
            MoreTabView()
                .tabItem { Label(l10n.tabMore, systemImage: "ellipsis.circle") }
                .tag(AppTab.more)
        }
        .tint(Palette.accent)
        .onAppear {
            SyncCoordinator.shared.attach(store: store, liveActivity: liveActivity)
            liveActivity.refreshAuthorization()
            applyLaunchArguments()
        }
        .onOpenURL { url in
            handle(url)
        }
        .onChange(of: scenePhase) { _, phase in
            SyncCoordinator.shared.scenePhaseChanged(isActive: phase == .active)
            if phase == .active {
                // Live Activities may have been toggled in Settings while we were away,
                // and a running activity's timer text needs a fresh range after a day
                // boundary passed while the app was suspended.
                liveActivity.refreshAuthorization()
                liveActivity.refreshDisplay(with: store.preferences)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            // Midnight, a time-zone change or a manual clock change: recompute the
            // timer ranges of a running Live Activity.
            liveActivity.refreshDisplay(with: store.preferences)
        }
    }

    /// Automation hooks for screenshots and UI checks:
    /// `-tab <clock|appearance|typography|time|more>` and `-preset <id>`.
    private func applyLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-tab"), index + 1 < arguments.count {
            switch arguments[index + 1].lowercased() {
            case "clock": selection = .clock
            case "appearance": selection = .appearance
            case "typography": selection = .typography
            case "time": selection = .time
            case "more": selection = .more
            default: break
            }
        }
        if let index = arguments.firstIndex(of: "-preset"), index + 1 < arguments.count,
           let preset = ClockPreset.preset(id: arguments[index + 1]) {
            store.apply(preset)
        }
        if arguments.contains("-liveActivity") {
            liveActivity.start(with: store.preferences)
        }
    }

    private func handle(_ url: URL) {
        guard url.scheme?.lowercased() == "lumaclock" else { return }
        let host = url.host?.lowercased() ?? ""
        let parts = url.pathComponents.filter { $0 != "/" }
        switch host {
        case "preset":
            if let id = parts.first, let preset = ClockPreset.preset(id: id) {
                withAnimation(.easeOut(duration: 0.2)) { store.apply(preset) }
                selection = .clock
            }
        case "style":
            if let id = parts.first, let style = store.savedStyles.first(where: { $0.id == id }) {
                withAnimation(.easeOut(duration: 0.2)) { store.apply(style) }
                selection = .clock
            }
        case "tab":
            switch parts.first?.lowercased() {
            case "clock": selection = .clock
            case "appearance": selection = .appearance
            case "typography": selection = .typography
            case "time": selection = .time
            case "more": selection = .more
            default: break
            }
        default:
            break
        }
    }
}
