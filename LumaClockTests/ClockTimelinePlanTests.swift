import XCTest
#if canImport(LumaClockCore)
@testable import LumaClockCore
@testable import LumaClockUI
#else
@testable import LumaClock
#endif

final class ClockTimelinePlanTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 8 * 3600)!
        return calendar
    }

    private func preferences(_ configure: (inout ClockPreferences) -> Void = { _ in }) -> ClockPreferences {
        var preferences = ClockPreferences.standard
        configure(&preferences)
        return preferences
    }

    private func date(day: Int = 21, hour: Int, minute: Int, second: Int = 0) -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second
        return calendar.date(from: components)!
    }

    func testSecondsVisible24HourOnlyNeedsNowAndMidnight() {
        let now = date(hour: 14, minute: 30)
        let dates = ClockTimelinePlan.entryDates(
            from: now,
            preferences: preferences { $0.showSeconds = true; $0.use24Hour = true },
            calendar: calendar
        )
        XCTAssertEqual(dates, [now, date(day: 22, hour: 0, minute: 0)])
    }

    func testSecondsVisible12HourAddsOneAndThirteenOClock() {
        let now = date(hour: 8, minute: 10)
        let dates = ClockTimelinePlan.entryDates(
            from: now,
            preferences: preferences { $0.showSeconds = true; $0.use24Hour = false },
            calendar: calendar
        )
        XCTAssertEqual(dates, [
            now,
            date(hour: 13, minute: 0),
            date(day: 22, hour: 0, minute: 0)
        ])
    }

    func testSecondsVisible12HourJustAfterMidnightAddsOneOClock() {
        let now = date(hour: 0, minute: 30)
        let dates = ClockTimelinePlan.entryDates(
            from: now,
            preferences: preferences { $0.showSeconds = true; $0.use24Hour = false },
            calendar: calendar
        )
        XCTAssertEqual(dates, [
            now,
            date(hour: 1, minute: 0),
            date(hour: 13, minute: 0),
            date(day: 22, hour: 0, minute: 0)
        ])
    }

    func testSecondsVisible12HourInAfternoonDropsPastSwitch() {
        let now = date(hour: 14, minute: 30)
        let dates = ClockTimelinePlan.entryDates(
            from: now,
            preferences: preferences { $0.showSeconds = true; $0.use24Hour = false },
            calendar: calendar
        )
        XCTAssertEqual(dates, [now, date(day: 22, hour: 0, minute: 0)])
    }

    func testSecondsVisible12HourJustBeforeOneOClockIncludesSwitch() {
        let now = date(hour: 12, minute: 59, second: 30)
        let dates = ClockTimelinePlan.entryDates(
            from: now,
            preferences: preferences { $0.showSeconds = true; $0.use24Hour = false },
            calendar: calendar
        )
        XCTAssertEqual(dates, [
            now,
            date(hour: 13, minute: 0),
            date(day: 22, hour: 0, minute: 0)
        ])
    }

    func testSecondsVisiblePlanStaysTiny() {
        let now = date(hour: 9, minute: 15)
        let dates = ClockTimelinePlan.entryDates(
            from: now,
            preferences: preferences { $0.showSeconds = true; $0.use24Hour = false },
            calendar: calendar
        )
        XCTAssertLessThanOrEqual(dates.count, 4)
        XCTAssertEqual(dates, dates.sorted())
        XCTAssertEqual(Set(dates).count, dates.count)
    }

    func testHiddenSecondsKeepsMinuteAlignedEntries() {
        let now = date(hour: 14, minute: 30, second: 25)
        let dates = ClockTimelinePlan.entryDates(
            from: now,
            preferences: preferences { $0.showSeconds = false },
            calendar: calendar
        )
        XCTAssertEqual(dates.count, ClockTimelinePlan.minuteEntryCount + 1)
        XCTAssertEqual(dates.first, now)
        XCTAssertEqual(dates[1], date(hour: 14, minute: 31))
        XCTAssertEqual(dates.last, date(hour: 15, minute: 30))
        for (earlier, later) in zip(dates.dropFirst().dropLast(), dates.dropFirst().dropFirst()) {
            XCTAssertEqual(later.timeIntervalSince(earlier), 60, accuracy: 0.001)
        }
    }
}
