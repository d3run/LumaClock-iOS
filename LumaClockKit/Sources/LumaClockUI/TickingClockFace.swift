import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// System-updated ticking time text (`H:MM:SS`, plus an AM / PM marker in 12-hour
/// mode). Built on `Text(timerInterval:)`, which WidgetKit and ActivityKit refresh in
/// place every second — even when the app is not running and the phone is locked.
@MainActor
public struct TickingClockText: View {
    public let preferences: ClockPreferences
    public let referenceDate: Date
    public let fontSize: CGFloat
    /// Overrides the text color (e.g. white on the Dynamic Island or `.primary` on
    /// the Lock Screen so the system vibrancy applies).
    public let tint: Color?
    public let showsMeridiem: Bool

    public init(
        preferences: ClockPreferences,
        referenceDate: Date,
        fontSize: CGFloat,
        tint: Color? = nil,
        showsMeridiem: Bool = true
    ) {
        self.preferences = preferences
        self.referenceDate = referenceDate
        self.fontSize = fontSize
        self.tint = tint
        self.showsMeridiem = showsMeridiem
    }

    /// The closed range fed to `Text(timerInterval:)` so that the elapsed time equals
    /// the wall-clock time of day. In 24-hour mode that is simply time since midnight.
    /// In 12-hour mode the timer restarts at midnight or noon (so 1:00 PM reads
    /// `1:00:00`), and during the 12 o'clock hour the range is shifted back by twelve
    /// hours so it reads `12:xx:xx` instead of `0:xx:xx`.
    nonisolated public static func timerInterval(
        for preferences: ClockPreferences,
        referenceDate: Date,
        calendar: Calendar = .current
    ) -> ClosedRange<Date> {
        let dayStart = calendar.startOfDay(for: referenceDate)
        if preferences.use24Hour {
            return dayStart...dayStart.addingTimeInterval(86_400)
        }
        let hour = calendar.component(.hour, from: referenceDate)
        let halfDayStart = hour >= 12 ? dayStart.addingTimeInterval(43_200) : dayStart
        if hour % 12 == 0 {
            // 12:xx needs a range that starts twelve hours before the half day so the
            // elapsed time reads `12:xx:xx`; extend the end to a full day so the
            // current time stays inside the range.
            let windowStart = halfDayStart.addingTimeInterval(-43_200)
            return windowStart...windowStart.addingTimeInterval(86_400)
        }
        return halfDayStart...halfDayStart.addingTimeInterval(43_200)
    }

    public var body: some View {
        let calendar = Calendar.current
        let font = preferences.font(size: fontSize, weight: preferences.fontWeight)
        let kern = CGFloat(preferences.letterSpacing) * fontSize / 32
        let color = tint ?? preferences.textColor.color
        HStack(alignment: .firstTextBaseline, spacing: fontSize * 0.13) {
            timeText(calendar: calendar, font: font, kern: kern)
            if showsMeridiem, let meridiem = meridiemText(calendar: calendar) {
                Text(meridiem)
                    .font(.platform(preferences.font(size: fontSize * 0.27, weight: .semibold)))
                    .kerning(fontSize * 0.27 * 0.09)
                    .opacity(0.86)
            }
        }
        .foregroundStyle(color)
        .lineLimit(1)
    }

    @ViewBuilder
    private func timeText(calendar: Calendar, font: PlatformFont, kern: CGFloat) -> some View {
        if preferences.showSeconds {
            let interval = Self.timerInterval(for: preferences, referenceDate: referenceDate, calendar: calendar)
            Text(timerInterval: interval, countsDown: false, showsHours: true)
                .font(.platform(font))
                .kerning(kern)
        } else {
            // A static, locale-formatted time: the minute-aligned timeline supplies a
            // fresh entry each minute. `en_GB` gives a 24-hour clock, `en_US` a
            // 12-hour clock with AM / PM.
            Text(referenceDate, style: .time)
                .font(.platform(font))
                .kerning(kern)
                .environment(\.locale, Locale(identifier: preferences.use24Hour ? "en_GB" : "en_US"))
        }
    }

    private func meridiemText(calendar: Calendar) -> String? {
        // `Text(date, style: .time)` already carries AM / PM for the 12-hour locale.
        guard showsMeridiem, preferences.showSeconds, !preferences.use24Hour else { return nil }
        return calendar.component(.hour, from: referenceDate) < 12 ? "AM" : "PM"
    }
}

/// The full ticking clock face for widgets and the Live Activity: the same pill,
/// rim, shadow, glow and date row as the in-app Canvas face, rendered with the
/// system-updated ticking text so it keeps running while the app is suspended.
@MainActor
public struct TickingClockFace: View {
    public let preferences: ClockPreferences
    public let referenceDate: Date
    public let tint: Color?

    public init(preferences: ClockPreferences, referenceDate: Date, tint: Color? = nil) {
        self.preferences = preferences
        self.referenceDate = referenceDate
        self.tint = tint
    }

    public var body: some View {
        GeometryReader { geometry in
            let box = geometry.size
            let base = ClockTickingMetrics(preferences: preferences, referenceDate: referenceDate)
            let fit = min(
                box.width / max(1, base.naturalSize.width),
                box.height / max(1, base.naturalSize.height)
            )
            let scale = min(max(fit, 0.05), 6)
            let metrics = ClockTickingMetrics(preferences: preferences, referenceDate: referenceDate, scale: scale)
            face(metrics)
                .frame(width: metrics.naturalSize.width, height: metrics.naturalSize.height)
                .position(x: box.width / 2, y: box.height / 2)
        }
    }

    private func face(_ metrics: ClockTickingMetrics) -> some View {
        let textColor = preferences.textColor
        let display = ClockFormatter.display(for: referenceDate, preferences: preferences)
        let glowColor = preferences.glow > 0.001 ? textColor.color.opacity(preferences.glow) : Color.clear
        let content = VStack(spacing: metrics.dateSpacing) {
            TickingClockText(
                preferences: preferences,
                referenceDate: referenceDate,
                fontSize: metrics.fontSize,
                tint: tint
            )
            if let dateText = display.dateText {
                Text(dateText)
                    .font(.platform(preferences.font(size: metrics.dateSize, weight: .medium)))
                    .kerning(metrics.dateSize * 0.055 + metrics.tracking * 0.5)
                    .foregroundStyle((tint ?? textColor.color).opacity(0.82))
                    .lineLimit(1)
            }
        }
        .shadow(color: glowColor, radius: metrics.glowRadius)

        return ZStack {
            if metrics.hasBackground {
                pill(metrics)
            }
            content
        }
        .frame(width: metrics.naturalSize.width, height: metrics.naturalSize.height)
    }

    private func pill(_ metrics: ClockTickingMetrics) -> some View {
        let background = preferences.backgroundColor
        let fillAlpha: Double
        let rimTop: Double
        let rimBottom: Double
        let rimWidth: CGFloat

        switch preferences.backgroundStyle {
        case .transparent:
            fillAlpha = 0
            rimTop = 0
            rimBottom = 0
            rimWidth = 0
        case .glass:
            fillAlpha = preferences.backgroundOpacity * 0.62 * background.alpha
            rimTop = 0.30
            rimBottom = 0.05
            rimWidth = max(0.75, metrics.fontSize * 0.026)
        case .solid:
            fillAlpha = preferences.backgroundOpacity * background.alpha
            rimTop = 0.14
            rimBottom = 0.02
            rimWidth = max(0.75, metrics.fontSize * 0.026) * 0.8
        }

        return RoundedRectangle(cornerRadius: metrics.cornerRadius, style: .continuous)
            .fill(background.withAlpha(fillAlpha).color)
            .overlay(
                RoundedRectangle(cornerRadius: max(0, metrics.cornerRadius - rimWidth / 2), style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(rimTop), Color.white.opacity(rimBottom)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: rimWidth
                    )
                    .padding(rimWidth / 2)
            )
            .frame(width: metrics.pillSize.width, height: metrics.pillSize.height)
            .shadow(color: Color.black.opacity(preferences.dropShadow), radius: metrics.dropRadius, x: 0, y: metrics.dropOffset)
    }
}
