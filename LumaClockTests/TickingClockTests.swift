import XCTest
#if canImport(LumaClockCore)
@testable import LumaClockCore
@testable import LumaClockUI
#else
@testable import LumaClock
#endif

final class TickingClockTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 8 * 3600)!
        return calendar
    }

    private func preferences(_ configure: (inout ClockPreferences) -> Void = { _ in }) -> ClockPreferences {
        var preferences = ClockPreferences.standard
        preferences.use24Hour = true
        preferences.showSeconds = true
        preferences.showDate = false
        preferences.backgroundStyle = .glass
        configure(&preferences)
        return preferences
    }

    private func date(hour: Int, minute: Int, second: Int = 0) -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 21
        components.hour = hour
        components.minute = minute
        components.second = second
        return calendar.date(from: components)!
    }

    // MARK: - Timer interval

    func testTimerInterval24HourCoversWholeDayFromMidnight() {
        let prefs = preferences { $0.use24Hour = true }
        let range = TickingClockText.timerInterval(for: prefs, referenceDate: date(hour: 19, minute: 57), calendar: calendar)
        XCTAssertEqual(range.lowerBound, calendar.startOfDay(for: date(hour: 19, minute: 57)))
        XCTAssertEqual(range.upperBound.timeIntervalSince(range.lowerBound), 86_400, accuracy: 0.001)
        let elapsed = date(hour: 19, minute: 57, second: 43).timeIntervalSince(range.lowerBound)
        XCTAssertEqual(elapsed, 19 * 3600 + 57 * 60 + 43, accuracy: 0.001)
    }

    func testTimerInterval12HourRestartsAtNoon() {
        let prefs = preferences { $0.use24Hour = false }
        let range = TickingClockText.timerInterval(for: prefs, referenceDate: date(hour: 13, minute: 5), calendar: calendar)
        let noon = calendar.date(byAdding: .hour, value: 12, to: calendar.startOfDay(for: date(hour: 13, minute: 5)))!
        XCTAssertEqual(range.lowerBound, noon)
        XCTAssertEqual(range.upperBound.timeIntervalSince(range.lowerBound), 43_200, accuracy: 0.001)
        let elapsed = date(hour: 13, minute: 5, second: 9).timeIntervalSince(range.lowerBound)
        XCTAssertEqual(elapsed, 3600 + 5 * 60 + 9, accuracy: 0.001)
    }

    func testTimerInterval12HourMorningStartsAtMidnight() {
        let prefs = preferences { $0.use24Hour = false }
        let range = TickingClockText.timerInterval(for: prefs, referenceDate: date(hour: 7, minute: 33), calendar: calendar)
        XCTAssertEqual(range.lowerBound, calendar.startOfDay(for: date(hour: 7, minute: 33)))
        XCTAssertEqual(range.upperBound.timeIntervalSince(range.lowerBound), 43_200, accuracy: 0.001)
        let elapsed = date(hour: 7, minute: 33, second: 1).timeIntervalSince(range.lowerBound)
        XCTAssertEqual(elapsed, 7 * 3600 + 33 * 60 + 1, accuracy: 0.001)
    }

    func testTimerInterval12HourTwelveOClockReadsTwelveAndContainsNow() {
        let prefs = preferences { $0.use24Hour = false }
        let noonDate = date(hour: 12, minute: 30, second: 15)
        let noonRange = TickingClockText.timerInterval(for: prefs, referenceDate: noonDate, calendar: calendar)
        XCTAssertTrue(noonRange.contains(noonDate))
        let noonElapsed = noonDate.timeIntervalSince(noonRange.lowerBound)
        XCTAssertEqual(noonElapsed, 12 * 3600 + 30 * 60 + 15, accuracy: 0.001)

        let midnightDate = date(hour: 0, minute: 30, second: 15)
        let midnightRange = TickingClockText.timerInterval(for: prefs, referenceDate: midnightDate, calendar: calendar)
        XCTAssertTrue(midnightRange.contains(midnightDate))
        let midnightElapsed = midnightDate.timeIntervalSince(midnightRange.lowerBound)
        XCTAssertEqual(midnightElapsed, 12 * 3600 + 30 * 60 + 15, accuracy: 0.001)
    }

    // MARK: - Metrics

    func testMetricsScaleProportionally() {
        let prefs = preferences()
        let reference = date(hour: 19, minute: 22)
        let base = ClockTickingMetrics(preferences: prefs, referenceDate: reference, scale: 1, calendar: calendar)
        let doubled = ClockTickingMetrics(preferences: prefs, referenceDate: reference, scale: 2, calendar: calendar)
        XCTAssertEqual(doubled.fontSize, base.fontSize * 2, accuracy: 0.001)
        // Text widths follow the font's optical sizing, so allow a small deviation
        // from exact linear scaling.
        XCTAssertEqual(doubled.timeWidth / base.timeWidth, 2, accuracy: 0.05)
        XCTAssertEqual(doubled.naturalSize.width / base.naturalSize.width, 2, accuracy: 0.05)
        XCTAssertEqual(doubled.naturalSize.height / base.naturalSize.height, 2, accuracy: 0.05)
        XCTAssertEqual(doubled.pillSize.width / base.pillSize.width, 2, accuracy: 0.05)
    }

    func testMetricsReserveWidthForSeconds() {
        let reference = date(hour: 19, minute: 22)
        let withSeconds = ClockTickingMetrics(preferences: preferences { $0.showSeconds = true }, referenceDate: reference, calendar: calendar)
        let withoutSeconds = ClockTickingMetrics(preferences: preferences { $0.showSeconds = false }, referenceDate: reference, calendar: calendar)
        XCTAssertGreaterThan(withSeconds.timeWidth, withoutSeconds.timeWidth)
    }

    func testMetricsReserveMeridiemWidthIn12HourMode() {
        let reference = date(hour: 19, minute: 22)
        let twelve = ClockTickingMetrics(preferences: preferences { $0.use24Hour = false }, referenceDate: reference, calendar: calendar)
        let twentyFour = ClockTickingMetrics(preferences: preferences { $0.use24Hour = true }, referenceDate: reference, calendar: calendar)
        XCTAssertGreaterThan(twelve.timeWidth, twentyFour.timeWidth)
        XCTAssertGreaterThan(twelve.timeRowHeight, 0)
    }

    func testMetricsBackgroundAndPill() {
        let reference = date(hour: 19, minute: 22)
        let glass = ClockTickingMetrics(preferences: preferences { $0.backgroundStyle = .glass }, referenceDate: reference, calendar: calendar)
        XCTAssertTrue(glass.hasBackground)
        XCTAssertGreaterThan(glass.pillSize.width, glass.timeWidth)
        XCTAssertGreaterThan(glass.naturalSize.width, glass.pillSize.width)

        let clear = ClockTickingMetrics(preferences: preferences { $0.backgroundStyle = .transparent }, referenceDate: reference, calendar: calendar)
        XCTAssertFalse(clear.hasBackground)
        XCTAssertEqual(clear.pillSize.width, clear.timeWidth, accuracy: 0.01)
        XCTAssertLessThan(clear.naturalSize.width, glass.naturalSize.width)
    }

    func testMetricsDateRowFollowsShowDate() {
        let reference = date(hour: 19, minute: 22)
        let withDate = ClockTickingMetrics(preferences: preferences { $0.showDate = true }, referenceDate: reference, calendar: calendar)
        XCTAssertTrue(withDate.hasDate)
        XCTAssertGreaterThan(withDate.dateWidth, 0)
        XCTAssertGreaterThan(withDate.naturalSize.height, 0)

        let withoutDate = ClockTickingMetrics(preferences: preferences { $0.showDate = false }, referenceDate: reference, calendar: calendar)
        XCTAssertFalse(withoutDate.hasDate)
        XCTAssertEqual(withoutDate.dateWidth, 0)
        XCTAssertLessThan(withoutDate.naturalSize.height, withDate.naturalSize.height)
    }
}
