import CoreGraphics
import CoreText
import Foundation

/// Geometry derived from the font size. Everything scales proportionally so the
/// face keeps its exact proportions at any size.
public struct ClockMetrics {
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
    public let baseFont: PlatformFont
    public let dateFont: PlatformFont
    public let meridiemFont: PlatformFont
    public let digitWidth: CGFloat
    public let colonWidth: CGFloat

    public init(preferences: ClockPreferences) {
        let s = CGFloat(preferences.fontSize)
        fontSize = s

        let base = preferences.font(size: s, weight: preferences.fontWeight)
        baseFont = base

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

        dateFont = preferences.font(size: dateSize, weight: .medium)
        meridiemFont = preferences.font(size: meridiemSize, weight: .semibold)

        let ctBase = base as CTFont
        func width(_ text: String) -> CGFloat {
            let attributes: [NSAttributedString.Key: Any] = [
                NSAttributedString.Key(kCTFontAttributeName as String): ctBase
            ]
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
            return CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        }
        let widths = (0...9).map { width("\($0)") }
        digitWidth = widths.max() ?? s * 0.6
        colonWidth = width(":")
    }

    /// Metrics only depend on typography and corner radius, so the ticker reuses the
    /// same fonts and digit measurements every second instead of rebuilding them.
    private struct Key: Hashable {
        let fontSize: Double
        let fontFamily: ClockFontFamily
        let customFontFamily: String?
        let fontWeight: ClockFontWeight
        let letterSpacing: Double
        let cornerRadius: Double
    }

    @MainActor private static var cache: [Key: ClockMetrics] = [:]
    private static let cacheLimit = 8

    @MainActor
    public static func cached(for preferences: ClockPreferences) -> ClockMetrics {
        let key = Key(
            fontSize: preferences.fontSize,
            fontFamily: preferences.fontFamily,
            customFontFamily: preferences.customFontFamily,
            fontWeight: preferences.fontWeight,
            letterSpacing: preferences.letterSpacing,
            cornerRadius: preferences.cornerRadius
        )
        if let existing = cache[key] { return existing }
        let metrics = ClockMetrics(preferences: preferences)
        if cache.count >= cacheLimit { cache.removeAll(keepingCapacity: true) }
        cache[key] = metrics
        return metrics
    }

    /// Releases cached fonts and measurements when no longer needed.
    @MainActor
    public static func clearCache() {
        cache.removeAll(keepingCapacity: false)
    }
}

/// Everything needed to draw one frame of the clock: layout, CoreText lines and
/// colors. Built on demand from preferences + display and drawn into any CGContext
/// (SwiftUI `Canvas`, widget snapshots, Live Activity views).
///
/// Coordinates follow CoreGraphics' bottom-left origin. Callers drawing into a
/// top-left context (SwiftUI) flip the vertical axis before calling `drawFace`.
public struct ClockFaceScene {
    public struct PlacedLine {
        public let line: CTLine
        public let origin: CGPoint
    }

    public let preferences: ClockPreferences
    public let metrics: ClockMetrics
    public let size: CGSize
    public let hasBackground: Bool
    public let pillRect: CGRect
    public let cornerRadius: CGFloat
    public let digits: [PlacedLine]
    public let colons: [PlacedLine]
    public let dateLine: PlacedLine?
    public let meridiemLine: PlacedLine?

    private enum Token {
        case digit(Character)
        case colon
    }

    public init(preferences: ClockPreferences, display: ClockDisplay, metrics: ClockMetrics) {
        self.preferences = preferences
        self.metrics = metrics

        let textColor = preferences.textColor
        let digitColor = textColor.cgColor
        let colonColor = textColor.cgColor
        let dateColor = textColor.withAlpha(textColor.alpha * 0.82).cgColor
        let meridiemColor = textColor.withAlpha(textColor.alpha * 0.86).cgColor

        var tokens: [Token] = []
        for character in display.hour { tokens.append(.digit(character)) }
        tokens.append(.colon)
        for character in display.minute { tokens.append(.digit(character)) }
        if preferences.showSeconds {
            tokens.append(.colon)
            for character in display.second { tokens.append(.digit(character)) }
        }

        let baseFont = metrics.baseFont
        let baseAscent = max(0, baseFont.ascender)
        let baseDescent = max(0, -baseFont.descender)
        let baseLeading = max(0, baseFont.leading)

        let meridiemFont = metrics.meridiemFont
        let meridiemAscent = max(0, meridiemFont.ascender)
        let meridiemDescent = max(0, -meridiemFont.descender)
        let meridiemLeading = max(0, meridiemFont.leading)

        let dateFont = metrics.dateFont
        let dateAscent = max(0, dateFont.ascender)
        let dateDescent = max(0, -dateFont.descender)
        let dateLeading = max(0, dateFont.leading)

        let hasMeridiem = display.meridiem != nil
        let aboveBaseline = max(baseAscent, hasMeridiem ? meridiemAscent : 0)
        let belowBaseline = max(baseDescent + baseLeading, hasMeridiem ? meridiemDescent + meridiemLeading : 0)
        let timeRowHeight = aboveBaseline + belowBaseline

        let tokenSlotWidths: [CGFloat] = tokens.map { token in
            switch token {
            case .digit: return metrics.digitWidth
            case .colon: return metrics.colonWidth
            }
        }
        let digitsRowWidth = tokenSlotWidths.reduce(0, +) + metrics.tracking * CGFloat(max(0, tokens.count - 1))

        let meridiemKern = metrics.meridiemSize * 0.09
        let meridiemText = display.meridiem.map { Self.makeLine($0, font: meridiemFont, color: meridiemColor, kern: meridiemKern) }
        let meridiemWidth = meridiemText.map { CGFloat(CTLineGetTypographicBounds($0, nil, nil, nil)) } ?? 0
        let timeRowWidth = digitsRowWidth + (meridiemText != nil ? metrics.meridiemSpacing + meridiemWidth : 0)

        let dateKern = metrics.dateSize * 0.055 + metrics.tracking * 0.5
        let dateTextLine = display.dateText.map { Self.makeLine($0, font: dateFont, color: dateColor, kern: dateKern) }
        let dateWidth = dateTextLine.map { CGFloat(CTLineGetTypographicBounds($0, nil, nil, nil)) } ?? 0
        let dateHeight = dateTextLine != nil ? dateAscent + dateDescent + dateLeading : 0

        let contentWidth = max(timeRowWidth, dateWidth)
        let contentHeight = timeRowHeight + (dateTextLine != nil ? metrics.dateSpacing + dateHeight : 0)

        let hasBackground = preferences.backgroundStyle != .transparent
        self.hasBackground = hasBackground
        let padH = hasBackground ? metrics.horizontalPadding : 0
        let padV = hasBackground ? metrics.verticalPadding : 0
        let pillWidth = contentWidth + padH * 2
        let pillHeight = contentHeight + padV * 2
        let margin = metrics.margin
        let totalSize = CGSize(width: pillWidth + margin * 2, height: pillHeight + margin * 2)

        self.size = totalSize
        let pill = CGRect(x: margin, y: margin, width: pillWidth, height: pillHeight)
        self.pillRect = pill
        let clampedRadius = max(0, metrics.cornerRadius)
        self.cornerRadius = min(clampedRadius, min(pillWidth, pillHeight) / 2)

        let contentLeft = pill.minX + padH
        let contentTop = pill.maxY - padV
        let timeRowX = contentLeft + (contentWidth - timeRowWidth) / 2
        let baselineY = contentTop - aboveBaseline

        var digitLines: [PlacedLine] = []
        var colonLines: [PlacedLine] = []
        var cursorX = timeRowX
        for (index, token) in tokens.enumerated() {
            let slotWidth = tokenSlotWidths[index]
            switch token {
            case .digit(let character):
                let line = Self.makeLine(String(character), font: baseFont, color: digitColor, kern: 0)
                let lineWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
                let originX = cursorX + (slotWidth - lineWidth) / 2
                digitLines.append(PlacedLine(line: line, origin: CGPoint(x: originX, y: baselineY)))
            case .colon:
                let line = Self.makeLine(":", font: baseFont, color: colonColor, kern: 0)
                let lineWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
                let originX = cursorX + (slotWidth - lineWidth) / 2
                colonLines.append(PlacedLine(line: line, origin: CGPoint(x: originX, y: baselineY)))
            }
            cursorX += slotWidth + (index < tokens.count - 1 ? metrics.tracking : 0)
        }
        self.digits = digitLines
        self.colons = colonLines

        if let meridiemText {
            let originX = timeRowX + digitsRowWidth + metrics.meridiemSpacing
            self.meridiemLine = PlacedLine(line: meridiemText, origin: CGPoint(x: originX, y: baselineY))
        } else {
            self.meridiemLine = nil
        }

        if let dateTextLine {
            let originX = contentLeft + (contentWidth - dateWidth) / 2
            let dateTop = contentTop - timeRowHeight - metrics.dateSpacing
            let dateBaseline = dateTop - dateAscent
            self.dateLine = PlacedLine(line: dateTextLine, origin: CGPoint(x: originX, y: dateBaseline))
        } else {
            self.dateLine = nil
        }
    }

    private static func makeLine(_ text: String, font: PlatformFont, color: CGColor, kern: CGFloat) -> CTLine {
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font as CTFont,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
            NSAttributedString.Key(kCTKernAttributeName as String): kern
        ]
        return CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
    }

    // MARK: - Drawing

    /// Offset that centers the intrinsic scene inside a view whose bounds are larger.
    public func contentOffset(in bounds: CGRect) -> CGPoint {
        CGPoint(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2)
    }

    public func pillRect(in bounds: CGRect) -> CGRect {
        let offset = contentOffset(in: bounds)
        return pillRect.offsetBy(dx: offset.x, dy: offset.y)
    }

    public func roundedPillPath(in bounds: CGRect) -> CGPath {
        let rect = pillRect(in: bounds)
        let radius = min(cornerRadius, min(rect.width, rect.height) / 2)
        return CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    }

    /// Draws the background pill, digits, date and meridiem into `context`.
    /// Colons are drawn separately via `drawColons(in:colonAlpha:)` so callers can
    /// animate their opacity without rebuilding the scene.
    public func drawFace(in context: CGContext, bounds: CGRect, colonAlpha: CGFloat = 1) {
        let offset = contentOffset(in: bounds)
        context.saveGState()
        context.translateBy(x: offset.x, y: offset.y)
        drawBackground(in: context)
        for placed in digits { draw(placed, in: context, glow: true) }
        if let dateLine { draw(dateLine, in: context, glow: true) }
        if let meridiemLine { draw(meridiemLine, in: context, glow: true) }
        drawColons(in: context, colonAlpha: colonAlpha)
        context.restoreGState()
    }

    public func drawColons(in context: CGContext, colonAlpha: CGFloat = 1) {
        guard colonAlpha > 0.001 else { return }
        context.saveGState()
        context.setAlpha(colonAlpha)
        for placed in colons { draw(placed, in: context, glow: true) }
        context.restoreGState()
    }

    private func draw(_ placed: PlacedLine, in context: CGContext, glow: Bool) {
        context.saveGState()
        if glow, preferences.glow > 0.001 {
            let color = preferences.textColor.cgColor.copy(alpha: CGFloat(preferences.glow)) ?? preferences.textColor.cgColor
            context.setShadow(offset: .zero, blur: metrics.glowRadius, color: color)
        }
        context.textMatrix = .identity
        context.textPosition = placed.origin
        CTLineDraw(placed.line, context)
        context.restoreGState()
    }

    private func drawBackground(in context: CGContext) {
        guard hasBackground else { return }
        let rect = pillRect
        let radius = min(cornerRadius, min(rect.width, rect.height) / 2)
        let shape = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
        let background = preferences.backgroundColor
        let fillAlpha: CGFloat
        let rimTop: CGFloat
        let rimBottom: CGFloat
        let rimWidth: CGFloat

        switch preferences.backgroundStyle {
        case .transparent:
            return
        case .glass:
            fillAlpha = CGFloat(preferences.backgroundOpacity * 0.62) * CGFloat(background.alpha)
            rimTop = 0.30
            rimBottom = 0.05
            rimWidth = max(0.75, metrics.fontSize * 0.026)
        case .solid:
            fillAlpha = CGFloat(preferences.backgroundOpacity) * CGFloat(background.alpha)
            rimTop = 0.14
            rimBottom = 0.02
            rimWidth = max(0.75, metrics.fontSize * 0.026) * 0.8
        }

        context.saveGState()
        if preferences.dropShadow > 0.001 {
            context.setShadow(
                offset: CGSize(width: 0, height: -metrics.dropOffset),
                blur: metrics.dropRadius,
                color: CGColor(gray: 0, alpha: CGFloat(preferences.dropShadow))
            )
        }
        context.addPath(shape)
        context.setFillColor(background.withAlpha(fillAlpha).cgColor)
        context.fillPath()
        context.restoreGState()

        // Inner rim: inset by half the line width so the stroke stays inside the pill.
        let rimRect = rect.insetBy(dx: rimWidth / 2, dy: rimWidth / 2)
        let rimRadius = max(0, radius - rimWidth / 2)
        let rimPath = CGPath(roundedRect: rimRect, cornerWidth: rimRadius, cornerHeight: rimRadius, transform: nil)
        context.saveGState()
        context.addPath(rimPath)
        context.setLineWidth(rimWidth)
        context.replacePathWithStrokedPath()
        context.clip()

        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        let colors = [
            CGColor(srgbRed: 1, green: 1, blue: 1, alpha: rimTop),
            CGColor(srgbRed: 1, green: 1, blue: 1, alpha: rimBottom)
        ] as CFArray
        if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0, 1]) {
            context.drawLinearGradient(
                gradient,
                start: CGPoint(x: rect.minX, y: rect.maxY),
                end: CGPoint(x: rect.maxX, y: rect.minY),
                options: []
            )
        }
        context.restoreGState()
    }
}
