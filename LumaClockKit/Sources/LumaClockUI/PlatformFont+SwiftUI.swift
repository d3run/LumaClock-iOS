import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

extension Font {
    /// Wraps a resolved `UIFont` / `NSFont` (from `ClockPreferences.font(size:)` or
    /// `SystemFontCatalog`) as a SwiftUI font.
    public static func platform(_ font: PlatformFont) -> Font {
        #if canImport(UIKit)
        return Font(font as UIFont)
        #else
        return Font(font)
        #endif
    }
}
