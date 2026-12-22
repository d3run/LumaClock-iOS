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
        sync(with: preferences)
    }

    func start(with preferences: ClockPreferences) {
        refreshAuthorization()
        guard isEnabled else { return }
        Task {
            for stale in Activity<ClockActivityAttributes>.activities {
                await stale.end(nil, dismissalPolicy: .immediate)
            }
            let state = ClockActivityAttributes.ContentState(preferences: preferences)
            do {
                let activity = try Activity<ClockActivityAttributes>.request(
                    attributes: ClockActivityAttributes(),
                    content: ActivityContent(state: state, staleDate: nil),
                    pushType: nil
                )
                activityID = activity.id
            } catch {
                activityID = nil
            }
        }
    }

    func stop() {
        activityID = nil
        Task {
            for activity in Activity<ClockActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    func sync(with preferences: ClockPreferences) {
        guard let id = activityID else { return }
        let state = ClockActivityAttributes.ContentState(preferences: preferences)
        Task {
            for activity in Activity<ClockActivityAttributes>.activities where activity.id == id {
                await activity.update(ActivityContent(state: state, staleDate: nil))
            }
        }
    }
}
