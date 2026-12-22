import CoreGraphics
import Foundation

#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

/// Every font family installed on the device, used when the user picks a system font
/// instead of one of the curated presets. Family lists and face metadata are cached
/// because the clock re-renders every second and weight resolution runs on every edit.
public enum SystemFontCatalog {
    private struct Face {
        let postScriptName: String
        let bucket: ClockFontWeight
        let rank: CGFloat
    }

    private static var cachedFamilies: [String]?
    private static var cachedFaces: [String: [Face]] = [:]

    /// Sorted, visible font families available to the app.
    public static var families: [String] {
        if let cachedFamilies { return cachedFamilies }
        let names = rawFamilies()
            .filter { !$0.isEmpty && !$0.hasPrefix(".") && !$0.hasPrefix("_") }
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        cachedFamilies = names
        return names
    }

    /// Families whose names contain `query`, case-insensitively. An empty query
    /// returns every installed family.
    public static func families(matching query: String) -> [String] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return families }
        return families.filter { $0.localizedCaseInsensitiveContains(trimmed) }
    }

    /// Checks a single family without enumerating every installed font.
    public static func isAvailable(_ family: String) -> Bool {
        if let cachedFamilies { return cachedFamilies.contains(family) }
        guard !family.isEmpty else { return false }
        if cachedFaces[family] != nil { return true }
        return !rawFaces(for: family).isEmpty
    }

    /// Weight buckets the family actually ships with, in `ClockFontWeight` order.
    public static func availableWeights(for family: String) -> [ClockFontWeight] {
        let faces = uprightFaces(for: family)
        guard !faces.isEmpty else { return ClockFontWeight.allCases }
        let buckets = Set(faces.map(\.bucket))
        let ordered = ClockFontWeight.allCases.filter { buckets.contains($0) }
        return ordered.isEmpty ? ClockFontWeight.allCases : ordered
    }

    public static func isSingleWeight(_ family: String) -> Bool {
        availableWeights(for: family).count == 1
    }

    /// Picks the closest weight the family actually ships with.
    public static func resolvedWeight(_ weight: ClockFontWeight, for family: String) -> ClockFontWeight {
        let weights = availableWeights(for: family)
        if weights.contains(weight) { return weight }
        return weights.min { abs($0.order - weight.order) < abs($1.order - weight.order) } ?? .regular
    }

    /// Resolves a concrete font for the family, falling back gracefully if the font
    /// was removed or has no usable face.
    public static func platformFont(family: String, size: CGFloat, weight: ClockFontWeight) -> PlatformFont {
        let resolved = resolvedWeight(weight, for: family)
        let faces = uprightFaces(for: family)
        if let face = bestFace(for: resolved, in: faces), let font = makeFont(named: face.postScriptName, size: size) {
            return font
        }
        if let font = fallbackFamilyFont(family: family, size: size, weight: resolved) {
            return font
        }
        return PlatformFont.systemFont(ofSize: size, weight: resolved.platformWeight)
    }

    /// Drops cached metadata so newly installed fonts show up without a relaunch.
    public static func reload() {
        cachedFamilies = nil
        cachedFaces.removeAll()
    }

    // MARK: - Face metadata

    private static func uprightFaces(for family: String) -> [Face] {
        if let cached = cachedFaces[family] { return cached }
        let faces = rawFaces(for: family)
        var upright: [Face] = []
        var all: [Face] = []
        for face in faces {
            all.append(face)
            if !isItalic(face.postScriptName) { upright.append(face) }
        }
        // Families that only ship italic faces still need to be selectable.
        let result = upright.isEmpty ? all : upright
        cachedFaces[family] = result
        return result
    }

    private static func isItalic(_ name: String) -> Bool {
        let lower = name.lowercased()
        return lower.contains("italic") || lower.contains("oblique")
    }

    private static func bestFace(for weight: ClockFontWeight, in faces: [Face]) -> Face? {
        let matching = faces.filter { $0.bucket == weight }
        let pool = matching.isEmpty ? faces : matching
        let target = CGFloat(weight.order)
        return pool.min { abs($0.rank - target) < abs($1.rank - target) }
    }

    // MARK: - Platform plumbing

    #if canImport(UIKit)
    private static func rawFamilies() -> [String] {
        UIFont.familyNames
    }

    private static func rawFaces(for family: String) -> [Face] {
        UIFont.fontNames(forFamilyName: family).compactMap { name in
            guard let font = UIFont(name: name, size: 12) else { return nil }
            let traits = font.fontDescriptor.object(forKey: .traits) as? [UIFontDescriptor.TraitKey: Any]
            let raw = (traits?[.weight] as? NSNumber)?.doubleValue ?? 0
            return Face(postScriptName: name, bucket: bucket(forTraitWeight: raw), rank: rank(forTraitWeight: raw))
        }
    }

    private static func makeFont(named name: String, size: CGFloat) -> PlatformFont? {
        UIFont(name: name, size: size)
    }

    private static func fallbackFamilyFont(family: String, size: CGFloat, weight: ClockFontWeight) -> PlatformFont? {
        nil
    }

    /// UIFont.Weight raw values: light -0.4, regular 0, medium 0.23, semibold 0.3, bold 0.4.
    private static func bucket(forTraitWeight raw: Double) -> ClockFontWeight {
        switch raw {
        case ..<(-0.2): return .light
        case ..<0.115: return .regular
        case ..<0.265: return .medium
        case ..<0.35: return .semibold
        default: return .bold
        }
    }

    private static func rank(forTraitWeight raw: Double) -> CGFloat {
        switch bucket(forTraitWeight: raw) {
        case .light: return 0
        case .regular: return 1
        case .medium: return 2
        case .semibold: return 3
        case .bold: return 4
        }
    }
    #else
    private static func rawFamilies() -> [String] {
        NSFontManager.shared.availableFontFamilies
    }

    private static func rawFaces(for family: String) -> [Face] {
        guard let members = NSFontManager.shared.availableMembers(ofFontFamily: family) else { return [] }
        var faces: [Face] = []
        for member in members {
            guard let name = member.first as? String else { continue }
            let weight = (member.count > 2 ? member[2] as? Int : nil) ?? 5
            let italic = (member.count > 3 ? member[3] as? Bool : nil) ?? false
            let bucket = bucket(forManagerWeight: weight)
            faces.append(Face(
                postScriptName: name,
                bucket: bucket,
                rank: CGFloat(bucket.order) + (italic ? 0.01 : 0)
            ))
        }
        return faces
    }

    private static func makeFont(named name: String, size: CGFloat) -> PlatformFont? {
        NSFont(name: name, size: size)
    }

    private static func fallbackFamilyFont(family: String, size: CGFloat, weight: ClockFontWeight) -> PlatformFont? {
        NSFontManager.shared.font(
            withFamily: family,
            traits: [],
            weight: managerWeight(for: weight),
            size: size
        )
    }

    /// Maps NSFontManager's 0–15 weight scale onto our five weight buckets.
    private static func bucket(forManagerWeight weight: Int) -> ClockFontWeight {
        switch weight {
        case ...3: return .light
        case 4...5: return .regular
        case 6: return .medium
        case 7...8: return .semibold
        default: return .bold
        }
    }

    private static func managerWeight(for weight: ClockFontWeight) -> Int {
        switch weight {
        case .light: return 3
        case .regular: return 5
        case .medium: return 6
        case .semibold: return 8
        case .bold: return 9
        }
    }
    #endif
}
