import CoreGraphics
import Foundation

#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

public enum ClockFontWeight: String, Codable, CaseIterable, Identifiable, Sendable {
    case light
    case regular
    case medium
    case semibold
    case bold

    public var id: String { rawValue }

    public var order: Int {
        switch self {
        case .light: return 0
        case .regular: return 1
        case .medium: return 2
        case .semibold: return 3
        case .bold: return 4
        }
    }

    public var platformWeight: PlatformFontWeight {
        switch self {
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        }
    }
}

public enum ClockFontFamily: String, Codable, CaseIterable, Identifiable, Sendable {
    case rounded
    case system
    case mono
    case avenirNext
    case dinAlternate
    case futura
    case georgia
    case didot

    public var id: String { rawValue }

    public var availableWeights: [ClockFontWeight] {
        switch self {
        case .rounded, .system, .mono, .avenirNext:
            return [.light, .regular, .medium, .semibold, .bold]
        case .dinAlternate:
            return [.bold]
        case .futura:
            return [.medium, .bold]
        case .georgia, .didot:
            return [.regular, .bold]
        }
    }

    public var isSingleWeight: Bool { availableWeights.count == 1 }

    /// Picks the closest weight that the family actually ships with.
    public func resolvedWeight(_ weight: ClockFontWeight) -> ClockFontWeight {
        let weights = availableWeights
        if weights.contains(weight) { return weight }
        return weights.min { abs($0.order - weight.order) < abs($1.order - weight.order) } ?? .regular
    }

    private var faceNames: [ClockFontWeight: String] {
        switch self {
        case .rounded, .system, .mono:
            return [:]
        case .avenirNext:
            return [
                .light: "AvenirNext-Regular",
                .regular: "AvenirNext-Regular",
                .medium: "AvenirNext-Medium",
                .semibold: "AvenirNext-DemiBold",
                .bold: "AvenirNext-Bold"
            ]
        case .dinAlternate:
            return [.bold: "DINAlternate-Bold"]
        case .futura:
            return [.medium: "Futura-Medium", .bold: "Futura-Bold"]
        case .georgia:
            return [.regular: "Georgia", .bold: "Georgia-Bold"]
        case .didot:
            return [.regular: "Didot", .bold: "Didot-Bold"]
        }
    }

    /// Resolves a concrete font for the family at the given size. Uses UIKit on iOS
    /// and AppKit on macOS; both expose the same system rounded / mono / named faces.
    public func platformFont(size: CGFloat, weight: ClockFontWeight) -> PlatformFont {
        let resolved = resolvedWeight(weight)
        #if canImport(UIKit)
        switch self {
        case .rounded:
            let base = UIFont.systemFont(ofSize: size, weight: resolved.platformWeight)
            if let descriptor = base.fontDescriptor.withDesign(.rounded) {
                return UIFont(descriptor: descriptor, size: size)
            }
            return base
        case .system:
            return UIFont.systemFont(ofSize: size, weight: resolved.platformWeight)
        case .mono:
            return UIFont.monospacedSystemFont(ofSize: size, weight: resolved.platformWeight)
        case .avenirNext, .dinAlternate, .futura, .georgia, .didot:
            if let name = faceNames[resolved], let font = UIFont(name: name, size: size) {
                return font
            }
            return UIFont.systemFont(ofSize: size, weight: resolved.platformWeight)
        }
        #else
        switch self {
        case .rounded:
            let base = NSFont.systemFont(ofSize: size, weight: resolved.platformWeight)
            if let descriptor = base.fontDescriptor.withDesign(.rounded),
               let rounded = NSFont(descriptor: descriptor, size: size) {
                return rounded
            }
            return base
        case .system:
            return NSFont.systemFont(ofSize: size, weight: resolved.platformWeight)
        case .mono:
            return NSFont.monospacedSystemFont(ofSize: size, weight: resolved.platformWeight)
        case .avenirNext, .dinAlternate, .futura, .georgia, .didot:
            if let name = faceNames[resolved], let font = NSFont(name: name, size: size) {
                return font
            }
            return NSFont.systemFont(ofSize: size, weight: resolved.platformWeight)
        }
        #endif
    }
}
