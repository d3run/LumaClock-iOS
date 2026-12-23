import Foundation

#if canImport(ActivityKit)
import ActivityKit

/// Attributes for the LumaClock Live Activity. The appearance snapshot travels in
/// `ContentState` so the Lock Screen and Dynamic Island always render exactly what
/// the app last showed, even before the next preferences read.
public struct ClockActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        /// Slimmed to the rendering fields (see `ClockPreferences.activitySnapshot()`),
        /// so saved styles and recent-item histories neither bloat nor churn updates.
        public var preferences: ClockPreferences

        public init(preferences: ClockPreferences) {
            self.preferences = preferences.activitySnapshot()
        }
    }

    public var name: String

    public init(name: String = "LumaClock") {
        self.name = name
    }
}
#endif
