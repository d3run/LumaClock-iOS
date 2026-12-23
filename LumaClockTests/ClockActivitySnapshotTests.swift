import XCTest
#if canImport(LumaClockCore)
@testable import LumaClockCore
@testable import LumaClockUI
#else
@testable import LumaClock
#endif

final class ClockActivitySnapshotTests: XCTestCase {
    private func preferences() -> ClockPreferences {
        var preferences = ClockPreferences.standard
        preferences.presetID = "neon"
        preferences.textColor = RGBAColor(hex: 0x5BF6C9)
        preferences.fontSize = 42
        preferences.use24Hour = false
        preferences.showSeconds = true
        preferences.showDate = true
        preferences.glow = 0.8
        preferences.language = .simplifiedChinese
        preferences.lockPosition = true
        preferences.recentTextColors = [RGBAColor(hex: 0x112233)]
        preferences.recentBackgroundColors = [RGBAColor(hex: 0x445566)]
        preferences.recentSystemFonts = ["Avenir Next"]
        preferences.savedStyles = [SavedStyle(name: "Neon", preferences: preferences)]
        return preferences
    }

    func testSnapshotDropsListsAndSelectionOnly() {
        let full = preferences()
        let snapshot = full.activitySnapshot()
        XCTAssertNil(snapshot.presetID)
        XCTAssertNil(snapshot.activeStyleID)
        XCTAssertFalse(snapshot.lockPosition)
        XCTAssertTrue(snapshot.savedStyles.isEmpty)
        XCTAssertTrue(snapshot.recentTextColors.isEmpty)
        XCTAssertTrue(snapshot.recentBackgroundColors.isEmpty)
        XCTAssertTrue(snapshot.recentSystemFonts.isEmpty)

        // Everything the Live Activity renders is preserved.
        XCTAssertEqual(snapshot.textColor, full.textColor)
        XCTAssertEqual(snapshot.fontFamily, full.fontFamily)
        XCTAssertEqual(snapshot.customFontFamily, full.customFontFamily)
        XCTAssertEqual(snapshot.fontWeight, full.fontWeight)
        XCTAssertEqual(snapshot.fontSize, full.fontSize)
        XCTAssertEqual(snapshot.letterSpacing, full.letterSpacing)
        XCTAssertEqual(snapshot.backgroundStyle, full.backgroundStyle)
        XCTAssertEqual(snapshot.backgroundColor, full.backgroundColor)
        XCTAssertEqual(snapshot.backgroundOpacity, full.backgroundOpacity)
        XCTAssertEqual(snapshot.cornerRadius, full.cornerRadius)
        XCTAssertEqual(snapshot.dropShadow, full.dropShadow)
        XCTAssertEqual(snapshot.glow, full.glow)
        XCTAssertEqual(snapshot.use24Hour, full.use24Hour)
        XCTAssertEqual(snapshot.showSeconds, full.showSeconds)
        XCTAssertEqual(snapshot.blinkColon, full.blinkColon)
        XCTAssertEqual(snapshot.showDate, full.showDate)
        XCTAssertEqual(snapshot.showWeekday, full.showWeekday)
        XCTAssertEqual(snapshot.clockOpacity, full.clockOpacity)
        XCTAssertEqual(snapshot.language, full.language)
    }

    func testSnapshotsMatchWhenOnlyListsDiffer() {
        let first = preferences()
        var second = first
        second.savedStyles = []
        second.recentTextColors = []
        second.presetID = nil
        second.activeStyleID = "some-style"
        XCTAssertNotEqual(first, second)
        XCTAssertEqual(first.activitySnapshot(), second.activitySnapshot())
    }

    func testSnapshotIsStableAcrossEncodingRoundTrip() throws {
        let snapshot = preferences().activitySnapshot()
        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(ClockPreferences.self, from: data)
        XCTAssertEqual(decoded.activitySnapshot(), snapshot)
    }

    func testSnapshotEncodingIsSmallerThanFullPreferences() throws {
        let full = preferences()
        let encoder = JSONEncoder()
        let fullData = try encoder.encode(full)
        let snapshotData = try encoder.encode(full.activitySnapshot())
        XCTAssertLessThan(snapshotData.count, fullData.count)
    }
}
