import CoreGraphics
import CoreText
import Foundation

/// Layout for the ticking clock readout used by widgets and the Live Activity.
///
/// Widgets and Live Activities cannot run a timer of their own, so the ticking text
/// is built on `Text(timerInterval:)`, which the system updates in place — including
/// while the phone is locked. These metrics mirror `ClockMetrics` so the readout
/// keeps the same proportions as the in-app Canvas face.
public struct ClockTickingMetrics {
    public let fontSize: CGFloat
    public let tracking: CGFloat
    public let margin: CGFloat
    public let horizontalPadding: CGFloat
    public let verticalPadding: CGFloat
    public let cornerRadius: CGFloat
    public let dropRadius: CGFloat
    public let dropOffset: CGFloat
    public let glowRadius: CGFloat
    public let dateSize: CGFloat
    public let dateSpacing: CGFloat
    public let meridiemSize: CGFloat
    public let meridiemSpacing: CGFloat
    public let hasBackground: Bool
    public let timeWidth: CGFloat
    public let timeRowHeight: CGFloat
    public let dateWidth: CGFloat
    public let dateHeight: CGFloat
    public let hasDate: Bool
    public let pillSize: CGSize
    public let naturalSize: CGSize

    /// - Parameters:
    ///   - preferences: The look to lay out.
    ///   - referenceDate: The entry date, used for the date row and the AM / PM marker.
    ///   - scale: Uniform scale applied to the configured font size (used to fit a
    ///     widget slot or the Lock Screen card).
    public init(
        preferences: ClockPreferences,
        referenceDate: Date,
        scale: CGFloat = 1,
        calendar: Calendar = .current
    ) {
        let s = CGFloat(preferences.fontSize) * max(0.05, scale)
        fontSize = s

        tracking = CGFloat(preferences.letterSpacing) * s / 32
        margin = s * 0.36
        horizontalPadding = s * 0.34
        verticalPadding = s * 0.15
        cornerRadius = max(0, CGFloat(preferences.cornerRadius) * s / 32)
        dropRadius = s * 0.15
        dropOffset = s * 0.055
        glowRadius = s * 0.26
        dateSize = s * 0.27
        dateSpacing = s * 0.035
        meridiemSize = s * 0.27
        meridiemSpacing = s * 0.13

        let base = preferences.font(size: s, weight: preferences.fontWeight)

        func width(_ text: String, font: PlatformFont, kern: CGFloat) -> CGFloat {
            let attributes: [NSAttributedString.Key: Any] = [
                NSAttributedString.Key(kCTFontAttributeName as String): font as CTFont,
                NSAttributedString.Key(kCTKernAttributeName as String): kern
            ]
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
            return CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        }

        // Reserve room for the widest string the ticking readout can show so the
        // layout never jumps as digits change.
        let timeSample = preferences.showSeconds ? "00:00:00" : "00:00"
        var timeW = width(timeSample, font: base, kern: tracking)
        let hasMeridiem = !preferences.use24Hour
        if hasMeridiem {
            let meridiemFont = preferences.font(size: meridiemSize, weight: .semibold)
            timeW += meridiemSpacing + width("AM", font: meridiemFont, kern: meridiemSize * 0.09)
        }
        timeWidth = timeW

        var above = max(0, base.ascender)
        var below = max(0, -base.descender) + max(0, base.leading)
        if hasMeridiem {
            let meridiemFont = preferences.font(size: meridiemSize, weight: .semibold)
            above = max(above, max(0, meridiemFont.ascender))
            below = max(below, max(0, -meridiemFont.descender) + max(0, meridiemFont.leading))
        }
        timeRowHeight = above + below

        let dateFont = preferences.font(size: dateSize, weight: .medium)
        let dateText = ClockFormatter.display(for: referenceDate, preferences: preferences, calendar: calendar).dateText
        if let dateText {
            let dateKern = dateSize * 0.055 + tracking * 0.5
            dateWidth = width(dateText, font: dateFont, kern: dateKern)
            dateHeight = max(0, dateFont.ascender) + max(0, -dateFont.descender) + max(0, dateFont.leading)
            hasDate = true
        } else {
            dateWidth = 0
            dateHeight = 0
            hasDate = false
        }

        let contentWidth = max(timeW, dateWidth)
        let contentHeight = timeRowHeight + (hasDate ? dateSpacing + dateHeight : 0)
        let background = preferences.backgroundStyle != .transparent
        hasBackground = background
        let padH = background ? horizontalPadding : 0
        let padV = background ? verticalPadding : 0
        let pill = CGSize(width: contentWidth + padH * 2, height: contentHeight + padV * 2)
        pillSize = pill
        naturalSize = CGSize(width: pill.width + margin * 2, height: pill.height + margin * 2)
    }
}
