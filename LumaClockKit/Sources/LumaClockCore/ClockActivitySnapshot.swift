import Foundation

/// The rendering subset of `ClockPreferences` that travels in a Live Activity's
/// `ContentState`.
///
/// A Live Activity only draws the clock face, so the user's saved styles, recent
/// colours and recent fonts would just bloat every state update (and trigger
/// pointless updates whenever those lists change). Keeping the state small makes
/// each update cheaper to encode, hash and deliver.
extension ClockPreferences {
    /// Returns a copy stripped of everything the Live Activity never renders:
    /// saved styles, recent-colour and recent-font histories, selection ids and
    /// the desktop-only position lock.
    public func activitySnapshot() -> ClockPreferences {
        var snapshot = self
        snapshot.presetID = nil
        snapshot.activeStyleID = nil
        snapshot.lockPosition = false
        snapshot.recentTextColors = []
        snapshot.recentBackgroundColors = []
        snapshot.recentSystemFonts = []
        snapshot.savedStyles = []
        return snapshot
    }
}
