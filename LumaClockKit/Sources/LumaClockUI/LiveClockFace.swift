import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// The ticking clock face used by the app's hero header and previews. It owns a
/// `ClockTicker` aligned to wall-clock boundaries and gates ticks so hidden seconds
/// or a static colon do not trigger redundant redraws.
@MainActor
public struct LiveClockFace: View {
    public let preferences: ClockPreferences
    public let fittedSize: CGSize?

    @StateObject private var ticker: ClockTicker

    public init(preferences: ClockPreferences, fittedSize: CGSize? = nil) {
        self.preferences = preferences
        self.fittedSize = fittedSize
        _ticker = StateObject(wrappedValue: ClockTicker(now: Date(), autostart: true))
    }

    public var body: some View {
        let now = ticker.now
        let display = ClockFormatter.display(for: now, preferences: preferences)
        let dimmed = preferences.blinkColon && (Int(floor(now.timeIntervalSince1970)) % 2 == 1)
        ClockFaceView(preferences: preferences, display: display, colonDimmed: dimmed, fittedSize: fittedSize)
            .onAppear { configureTicker() }
            .onChange(of: preferences) { _, _ in configureTicker() }
    }

    private func configureTicker() {
        let needsSeconds = preferences.showSeconds || preferences.blinkColon
        ticker.interval = needsSeconds ? 1 : 60
        let snapshot = preferences
        ticker.tickKey = { date in
            let display = ClockFormatter.display(for: date, preferences: snapshot)
            let colonState = snapshot.blinkColon
                ? String(Int(floor(date.timeIntervalSince1970)) % 2)
                : "0"
            return "\(display.hour):\(display.minute):\(display.second):\(display.meridiem ?? ""):\(display.dateText ?? ""):\(colonState)"
        }
        ticker.refresh()
    }
}
