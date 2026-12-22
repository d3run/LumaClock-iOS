import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// A compact miniature of a look — preset or saved style — rendered with the same
/// face renderer as the live clock.
struct StylePreviewCard: View {
    let preferences: ClockPreferences
    let name: String
    let blurb: String
    let isSelected: Bool
    let width: CGFloat
    let date: Date

    var body: some View {
        let backdrop = PreviewBackdrop(textIsDark: preferences.textColor.isDark)
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                PreviewBackdropView(backdrop)
                StaticClockFace(
                    preferences: preferences,
                    date: date,
                    fittedSize: CGSize(width: width - 24, height: 56)
                )
            }
            .frame(width: width, height: 86)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? Palette.accent : Palette.cardBorder, lineWidth: isSelected ? 2.5 : 1)
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.textPrimary)
                    .lineLimit(1)
                Text(blurb)
                    .font(.caption2)
                    .foregroundStyle(Palette.textSecondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 2)
        }
        .frame(width: width)
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name), \(blurb)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
