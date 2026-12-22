import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// The two preview surfaces behind the live clock: a deep night gradient and a warm
/// paper gradient. Preset cards pick whichever gives their text contrast.
public enum PreviewBackdrop: String, CaseIterable, Identifiable, Sendable {
    case dark
    case light

    public var id: String { rawValue }

    public init(colorScheme: ColorScheme) {
        self = colorScheme == .dark ? .dark : .light
    }

    public init(textIsDark: Bool) {
        self = textIsDark ? .light : .dark
    }

    public func titleText(_ l10n: L10n) -> String {
        switch self {
        case .dark: return l10n.dark
        case .light: return l10n.light
        }
    }

    public var symbolName: String {
        switch self {
        case .dark: return "moon.stars.fill"
        case .light: return "sun.max.fill"
        }
    }

    /// Color used for pill labels and icons over the backdrop.
    public var labelColor: Color {
        switch self {
        case .dark: return Color.white
        case .light: return Color(red: 0x2A / 255.0, green: 0x24 / 255.0, blue: 0x1D / 255.0)
        }
    }

    public var pillBackground: Color {
        switch self {
        case .dark: return Color.black.opacity(0.28)
        case .light: return Color.white.opacity(0.55)
        }
    }

    public var activePillBackground: Color {
        switch self {
        case .dark: return Color.white.opacity(0.18)
        case .light: return Color.white.opacity(0.94)
        }
    }

    public var gradientColors: [Color] {
        switch self {
        case .dark:
            return [
                Color(red: 0x12 / 255.0, green: 0x16 / 255.0, blue: 0x24 / 255.0),
                Color(red: 0x1C / 255.0, green: 0x22 / 255.0, blue: 0x3A / 255.0),
                Color(red: 0x2A / 255.0, green: 0x22 / 255.0, blue: 0x38 / 255.0)
            ]
        case .light:
            return [
                Color(red: 0xFB / 255.0, green: 0xF7 / 255.0, blue: 0xEE / 255.0),
                Color(red: 0xF0 / 255.0, green: 0xE6 / 255.0, blue: 0xD8 / 255.0),
                Color(red: 0xE3 / 255.0, green: 0xEC / 255.0, blue: 0xF5 / 255.0)
            ]
        }
    }
}

/// Renders a preview backdrop filling its container.
public struct PreviewBackdropView: View {
    public let backdrop: PreviewBackdrop

    public init(_ backdrop: PreviewBackdrop) {
        self.backdrop = backdrop
    }

    public var body: some View {
        LinearGradient(
            colors: backdrop.gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
