import Foundation
import ActivityKit
import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// Owns the single LumaClock Live Activity: starting it, keeping its appearance in
/// sync with the store and ending it again.
@MainActor
final class LiveActivityController: ObservableObject {
    @Published private(set) var activityID: String?
    @Published private(set) var isEnabled: Bool = ActivityAuthorizationInfo().areActivitiesEnabled

    /// The last state handed to ActivityKit. Used to drop redundant updates (for
    /// example a change to a saved style that the Live Activity never renders).
    private var lastSyncedState: ClockActivityAttributes.ContentState?
    /// The newest state waiting to be delivered while an update is in flight.
    private var desiredState: ClockActivityAttributes.ContentState?
    private var syncTask: Task<Void, Never>?

    var isActive: Bool { activityID != nil }

    func refreshAuthorization() {
        isEnabled = ActivityAuthorizationInfo().areActivitiesEnabled
    }

    /// Picks up an activity that survived an app relaunch so the toggle and the
    /// Lock Screen stay in agreement.
    func adoptExisting(with preferences: ClockPreferences) {
        refreshAuthorization()
        guard activityID == nil, let existing = Activity<ClockActivityAttributes>.activities.first else { return }
        activityID = existing.id
        lastSyncedState = nil
        sync(with: preferences)
    }

    func start(with preferences: ClockPreferences) {
        refreshAuthorization()
        guard isEnabled else { return }
        let state = ClockActivityAttributes.ContentState(preferences: preferences)
        Task {
            for stale in Activity<ClockActivityAttributes>.activities {
                await stale.end(nil, dismissalPolicy: .immediate)
            }
            do {
                let activity = try Activity<ClockActivityAttributes>.request(
                    attributes: ClockActivityAttributes(),
                    content: ActivityContent(state: state, staleDate: nil),
                    pushType: nil
                )
                activityID = activity.id
                lastSyncedState = state
            } catch {
                activityID = nil
                lastSyncedState = nil
            }
        }
    }

    func stop() {
        activityID = nil
        lastSyncedState = nil
        desiredState = nil
        syncTask?.cancel()
        syncTask = nil
        Task {
            for activity in Activity<ClockActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    /// Re-renders the running activity even when the appearance is unchanged, so
    /// time-dependent views recompute their timer range (after the app returns to
    /// the foreground or when the day / half-day rolls over while it is open).
    func refreshDisplay(with preferences: ClockPreferences) {
        guard activityID != nil else { return }
        lastSyncedState = nil
        sync(with: preferences)
    }

    /// Sends the latest appearance to the running activity. Updates are coalesced:
    /// at most one `activity.update` is in flight, and if the appearance changes
    /// again meanwhile only the newest state is delivered next. Identical states are
    /// skipped entirely.
    func sync(with preferences: ClockPreferences) {
        guard activityID != nil else { return }
        let state = ClockActivityAttributes.ContentState(preferences: preferences)
        guard state != lastSyncedState, state != desiredState else { return }
        desiredState = state
        guard syncTask == nil else { return }
        syncTask = Task { @MainActor [weak self] in
            while let self {
                guard let next = self.desiredState, let id = self.activityID else { break }
                self.desiredState = nil
                guard next != self.lastSyncedState else { continue }
                for activity in Activity<ClockActivityAttributes>.activities where activity.id == id {
                    await activity.update(ActivityContent(state: next, staleDate: nil))
                }
                guard !Task.isCancelled else { break }
                self.lastSyncedState = next
            }
            self?.syncTask = nil
        }
    }
}
