import Foundation
import WidgetKit
import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// Bridges preference changes to the surfaces that live outside the app: widget
/// timelines and the Live Activity.
///
/// - Live Activity updates are debounced (rapid slider drags collapse into one
///   update) and only sent when the rendered appearance actually changed.
/// - Widget timelines are **not** reloaded while the app is in the foreground: the
///   user cannot see Home Screen widgets then, and every reload spends the widget's
///   refresh budget. Changes are flushed once when the app leaves the foreground
///   (or immediately when it is already in the background).
@MainActor
final class SyncCoordinator {
    static let shared = SyncCoordinator()

    private var pending: Task<Void, Never>?
    private var store: ClockStore?
    private var liveActivity: LiveActivityController?
    private var isForeground = true
    private var widgetsNeedReload = false

    func attach(store: ClockStore, liveActivity: LiveActivityController) {
        guard self.store == nil else { return }
        self.store = store
        self.liveActivity = liveActivity
        store.onChange = { [weak self] in self?.schedule() }
        liveActivity.adoptExisting(with: store.preferences)
    }

    private func schedule() {
        widgetsNeedReload = true
        pending?.cancel()
        pending = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 250_000_000)
            guard !Task.isCancelled, let self, let store = self.store else { return }
            self.liveActivity?.sync(with: store.preferences)
            if !self.isForeground { self.reloadWidgetsIfNeeded() }
        }
    }

    /// Called by the root view whenever the scene phase changes. Leaving the
    /// foreground flushes both surfaces right away, before the app can be suspended.
    func scenePhaseChanged(isActive: Bool) {
        isForeground = isActive
        guard !isActive else { return }
        pending?.cancel()
        pending = nil
        if let store {
            liveActivity?.sync(with: store.preferences)
        }
        reloadWidgetsIfNeeded()
    }

    private func reloadWidgetsIfNeeded() {
        guard widgetsNeedReload else { return }
        widgetsNeedReload = false
        WidgetCenter.shared.reloadAllTimelines()
    }
}
