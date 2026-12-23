import Foundation

/// Plans the timeline entries a LumaClock widget needs.
///
/// WidgetKit re-renders a widget for every timeline entry, so the number of entries
/// is the main lever on widget battery use. Seconds are drawn with a system-updated
/// timer text that keeps ticking without any timeline refresh, so a face with
/// seconds only needs entries when something else changes:
///
/// - midnight, when the date row rolls over and the 24-hour timer range restarts;
/// - 1:00 and 13:00 in 12-hour mode, when the 12-hour timer window switches;
/// - the current moment, to show the present look.
///
/// Without seconds the time is a static, locale-formatted string, so the timeline
/// keeps the classic one-entry-per-minute schedule for the next hour.
public enum ClockTimelinePlan {
    public static let minuteEntryCount = 60

    public static func entryDates(
        from now: Date,
        preferences: ClockPreferences,
        calendar: Calendar = .current
    ) -> [Date] {
        guard preferences.showSeconds else {
            return minuteAlignedDates(from: now, calendar: calendar)
        }

        let dayStart = calendar.startOfDay(for: now)
        let nextMidnight = calendar.date(byAdding: .day, value: 1, to: dayStart)
            ?? dayStart.addingTimeInterval(86_400)

        var dates: [Date] = [now, nextMidnight]
        if !preferences.use24Hour {
            for hour in [1, 13] {
                let today = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: now) ?? now
                let next = today > now
                    ? today
                    : calendar.date(byAdding: .day, value: 1, to: today) ?? today
                if next < nextMidnight, !dates.contains(next) {
                    dates.append(next)
                }
            }
        }
        return dates.sorted()
    }

    private static func minuteAlignedDates(from now: Date, calendar: Calendar) -> [Date] {
        let minuteStart = calendar.dateInterval(of: .minute, for: now)?.start ?? now
        let nextBoundary = calendar.date(byAdding: .minute, value: 1, to: minuteStart)
            ?? now.addingTimeInterval(60)
        var dates: [Date] = [now]
        dates.reserveCapacity(minuteEntryCount + 1)
        for minute in 0..<minuteEntryCount {
            let date = calendar.date(byAdding: .minute, value: minute, to: nextBoundary) ?? nextBoundary
            dates.append(date)
        }
        return dates
    }
}
