import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

#if canImport(UIKit)
import UIKit
#endif

func backgroundStyleName(_ style: ClockBackgroundStyle, _ l10n: L10n) -> String {
    switch style {
    case .transparent: return l10n.transparent
    case .glass: return l10n.glass
    case .solid: return l10n.solid
    }
}

// MARK: - Cards & rows

struct SectionCard<Content: View>: View {
    let title: String?
    let subtitle: String?
    let content: Content

    init(_ title: String? = nil, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if title != nil || subtitle != nil {
                VStack(alignment: .leading, spacing: 4) {
                    if let title {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(Palette.textPrimary)
                    }
                    if let subtitle {
                        Text(subtitle)
                            .font(.footnote)
                            .foregroundStyle(Palette.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Palette.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Palette.cardBorder, lineWidth: 1)
        )
    }
}

struct ToggleRow: View {
    let title: String
    let subtitle: String?
    @Binding var isOn: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Palette.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Palette.accent)
        }
        .accessibilityElement(children: .combine)
    }
}

struct SliderRow: View {
    let title: String
    let valueText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Palette.textPrimary)
                Spacer()
                Text(valueText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Palette.textSecondary)
            }
            Slider(value: $value, in: range, step: step)
                .tint(Palette.accent)
                .accessibilityLabel(title)
                .accessibilityValue(valueText)
        }
    }
}

struct PillSegmented<Option: Hashable>: View {
    let options: [Option]
    let label: (Option) -> String
    @Binding var selection: Option

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                let selected = option == selection
                Button {
                    withAnimation(.easeOut(duration: 0.18)) { selection = option }
                } label: {
                    Text(label(option))
                        .font(.subheadline.weight(selected ? .semibold : .regular))
                        .foregroundStyle(selected ? Palette.onAccent : Palette.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(selected ? Palette.accent : Color.clear)
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Capsule().fill(Palette.fieldBg))
        .overlay(Capsule().strokeBorder(Palette.fieldBorder, lineWidth: 1))
    }
}

struct ChoiceCard: View {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.textPrimary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Palette.textSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Palette.accent : Palette.textTertiary)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? Palette.accent.opacity(0.10) : Palette.fieldBg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? Palette.accent : Palette.fieldBorder, lineWidth: isSelected ? 1.5 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct CheckRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(Palette.textPrimary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.accent)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Palette.accent.opacity(0.10) : Palette.fieldBg)
            )
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Live preview strip

/// A compact live clock on a contrast-matched backdrop, shown at the top of the
/// editing tabs so every change is visible immediately.
struct LivePreviewStrip: View {
    @EnvironmentObject private var store: ClockStore

    var body: some View {
        let preferences = store.preferences
        let backdrop = PreviewBackdrop(textIsDark: preferences.textColor.isDark)
        ZStack {
            PreviewBackdropView(backdrop)
            LiveClockFace(
                preferences: preferences,
                fittedSize: CGSize(width: 300, height: 116)
            )
            .padding(.horizontal, 10)
        }
        .frame(height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Palette.cardBorder, lineWidth: 1)
        )
    }
}

// MARK: - Swatches

struct SwatchGrid: View {
    let slot: ClockColorSlot
    let selected: RGBAColor
    let recents: [RGBAColor]
    let l10n: L10n
    let onSelect: (RGBAColor) -> Void
    let onCustom: () -> Void
    let onRemoveRecent: (RGBAColor) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 6)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(Array(ColorPalette.builtInColors(for: slot).enumerated()), id: \.offset) { _, color in
                    swatch(color, isRecent: false)
                }
                Button(action: onCustom) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Palette.fieldBg)
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Palette.fieldBorder, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    .aspectRatio(1, contentMode: .fit)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(l10n.iosCustomSwatch)
            }
            if !recents.isEmpty {
                Text(l10n.iosRecentColors)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.textTertiary)
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(Array(recents.enumerated()), id: \.offset) { _, color in
                        swatch(color, isRecent: true)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func swatch(_ color: RGBAColor, isRecent: Bool) -> some View {
        let isSelected = color.hexString == selected.hexString
        let isActive = isSelected
        Button {
            onSelect(color)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.color)
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.14), lineWidth: 1)
                if isSelected {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Palette.accent, lineWidth: 2.5)
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(color.isDark ? Color.white : Color.black)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(color.hexString)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .contextMenu {
            if isRecent {
                Button(role: .destructive) {
                    onRemoveRecent(color)
                } label: {
                    Label(l10n.removeColor, systemImage: "trash")
                }
                .disabled(isActive)
            }
        }
    }
}
