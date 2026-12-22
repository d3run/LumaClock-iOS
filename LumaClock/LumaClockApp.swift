import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

@main
@MainActor
struct LumaClockApp: App {
    @StateObject private var store: ClockStore
    @StateObject private var liveActivity = LiveActivityController()

    init() {
        _store = StateObject(wrappedValue: ClockStore(defaults: ClockStore.sharedDefaults()))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(liveActivity)
        }
    }
}
