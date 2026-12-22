import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// The LumaClock brand mark drawn with the same geometry as the app icon.
public struct BrandMarkView: View {
    public var size: CGFloat

    public init(size: CGFloat = 40) {
        self.size = size
    }

    public var body: some View {
        Canvas { context, canvasSize in
            context.withCGContext { cg in
                // The mark geometry is defined with a bottom-left origin; flip the
                // SwiftUI canvas so the crown and hands point up.
                cg.translateBy(x: 0, y: canvasSize.height)
                cg.scaleBy(x: 1, y: -1)
                BrandIconRenderer.drawMark(in: cg, size: canvasSize)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
