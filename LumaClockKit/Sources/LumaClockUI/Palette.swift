import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

extension Color {
    /// A color that resolves to `light` in light mode and `dark` in dark mode.
    public static func adaptive(light: UInt32, dark: UInt32) -> Color {
        #if canImport(UIKit)
        return Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
        #elseif canImport(AppKit)
        return Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
        #else
        return Color(red: Double((light >> 16) & 0xFF) / 255, green: Double((light >> 8) & 0xFF) / 255, blue: Double(light & 0xFF) / 255)
        #endif
    }

    public init(_ rgba: RGBAColor) {
        self = rgba.color
    }
}

#if canImport(UIKit)
extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}
#elseif canImport(AppKit)
extension NSColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}
#endif

/// Semantic colors shared by the app and widget chrome. Warm paper-and-ink neutrals
/// in light mode, deep graphite in dark mode, with a single amber accent.
public enum Palette {
    public static let accent = Color.adaptive(light: 0xC0761F, dark: 0xF3B45F)
    public static let accentText = Color.adaptive(light: 0xA96315, dark: 0xF6C078)
    public static let onAccent = Color(red: 0x1D / 255.0, green: 0x14 / 255.0, blue: 0x08 / 255.0)

    public static let contentBg = Color.adaptive(light: 0xF2EFE9, dark: 0x121318)
    public static let card = Color.adaptive(light: 0xFFFFFF, dark: 0x1E2128)
    public static let cardBorder = Color.adaptive(light: 0xE8E2D8, dark: 0x30343D)
    public static let fieldBg = Color.adaptive(light: 0xF2EFE9, dark: 0x2B2E36)
    public static let fieldBorder = Color.adaptive(light: 0xE4DED4, dark: 0x383C46)
    public static let textPrimary = Color.adaptive(light: 0x1F1D1A, dark: 0xF4F1EB)
    public static let textSecondary = Color.adaptive(light: 0x79736A, dark: 0x9B9FAA)
    public static let textTertiary = Color.adaptive(light: 0xA49D92, dark: 0x6F7480)
    public static let separator = Color.adaptive(light: 0xE5DFD5, dark: 0x2C3038)
    public static let success = Color.adaptive(light: 0x2F9E58, dark: 0x6FDD8B)
    public static let destructive = Color.adaptive(light: 0xC24B36, dark: 0xFF7A66)
}
