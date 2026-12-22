import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// The clock face rendered with the shared CoreText layout. Works in the app, in
/// widget timelines and in Live Activities because it only needs SwiftUI's `Canvas`.
@MainActor
public struct ClockFaceView: View {
    public let preferences: ClockPreferences
    public let display: ClockDisplay
    public let colonDimmed: Bool
    /// When set, the face scales uniformly to fit inside this box. When nil the view
    /// takes the face's natural, pixel-exact size.
    public let fittedSize: CGSize?

    public init(
        preferences: ClockPreferences,
        display: ClockDisplay,
        colonDimmed: Bool = false,
        fittedSize: CGSize? = nil
    ) {
        self.preferences = preferences
        self.display = display
        self.colonDimmed = colonDimmed
        self.fittedSize = fittedSize
    }

    public var body: some View {
        let metrics = ClockMetrics.cached(for: preferences)
        let scene = ClockFaceScene(preferences: preferences, display: display, metrics: metrics)
        let natural = scene.size
        let target = fittedSize ?? natural

        Canvas { context, size in
            guard size.width > 0, size.height > 0, natural.width > 0, natural.height > 0 else { return }
            let scale = min(size.width / natural.width, size.height / natural.height)
            let drawWidth = natural.width * scale
            let drawHeight = natural.height * scale
            let originX = (size.width - drawWidth) / 2
            let originY = (size.height - drawHeight) / 2
            context.withCGContext { cg in
                // Scene coordinates are bottom-left (CoreGraphics); flip the SwiftUI
                // canvas so the face is upright.
                cg.translateBy(x: originX, y: size.height - originY)
                cg.scaleBy(x: scale, y: -scale)
                scene.drawFace(
                    in: cg,
                    bounds: CGRect(origin: .zero, size: natural),
                    colonAlpha: colonDimmed ? 0.26 : 1
                )
            }
        }
        .frame(width: target.width, height: target.height)
        .opacity(preferences.clockOpacity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(display.accessibilityText)
    }
}

/// A face drawn at the natural size derived from the preferences' font size.
@MainActor
public struct StaticClockFace: View {
    public let preferences: ClockPreferences
    public let date: Date
    public let colonDimmed: Bool
    public let fittedSize: CGSize?

    public init(preferences: ClockPreferences, date: Date = Date(), colonDimmed: Bool = false, fittedSize: CGSize? = nil) {
        self.preferences = preferences
        self.date = date
        self.colonDimmed = colonDimmed
        self.fittedSize = fittedSize
    }

    public var body: some View {
        let display = ClockFormatter.display(for: date, preferences: preferences)
        ClockFaceView(preferences: preferences, display: display, colonDimmed: colonDimmed, fittedSize: fittedSize)
    }
}
