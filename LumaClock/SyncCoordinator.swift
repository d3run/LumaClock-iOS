import Foundation
import WidgetKit
import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// Bridges preference changes to the surfaces that live outside the app: widget
/// timelines and the Live Activity. Rapid edits (slider drags) are coalesced into a
/// single refresh.
@MainActor
final class SyncCoordinator {
    static let shared = SyncCoordinator()

    private var pending: Task<Void, Never>?
    private var store: ClockStore?
    private var liveActivity: LiveActivityController?

    func attach(store: ClockStore, liveActivity: LiveActivityController) {
        guard self.store == nil else { return }
        self.store = store
        self.liveActivity = liveActivity
        store.onChange = { [weak self] in self?.schedule() }
        liveActivity.adoptExisting(with: store.preferences)
    }

    private func schedule() {
        pending?.cancel()
        pending = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 250_000_000)
            guard !Task.isCancelled, let self, let store = self.store else { return }
            WidgetCenter.shared.reloadAllTimelines()
            self.liveActivity?.sync(with: store.preferences)
        }
    }
}
