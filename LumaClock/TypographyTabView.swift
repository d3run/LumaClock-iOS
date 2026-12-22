import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// Typeface, weight, size, tracking and the system font picker.
struct TypographyTabView: View {
    @EnvironmentObject private var store: ClockStore
    @State private var showFontPicker = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        let l10n = L10n(store.preferences.language)
        let preferences = store.preferences
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    LivePreviewStrip()
                    typefaceCard(preferences, l10n: l10n)
                    weightCard(preferences, l10n: l10n)
                    sizeCard(preferences, l10n: l10n)
                    systemFontCard(preferences, l10n: l10n)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Palette.contentBg.ignoresSafeArea())
            .navigationTitle(l10n.tabTypography)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showFontPicker) {
                SystemFontPickerView(
                    l10n: l10n,
                    selectedFamily: store.preferences.customFontFamily
                ) { family in
                    store.selectSystemFont(family)
                }
            }
        }
    }

    private func activeFontName(_ preferences: ClockPreferences, l10n: L10n) -> String {
        preferences.customFontFamily ?? l10n.fontFamilyName(preferences.fontFamily)
    }

    // MARK: - Typeface

    private func typefaceCard(_ preferences: ClockPreferences, l10n: L10n) -> some View {
        SectionCard(l10n.typeface, subtitle: l10n.iosTypographyHint) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(ClockFontFamily.allCases) { family in
                    let isSelected = !preferences.usesSystemFont && preferences.fontFamily == family
                    Button {
                        store.updateAppearance { updated in
                            updated.customFontFamily = nil
                            updated.fontFamily = family
                            updated.fontWeight = family.resolvedWeight(updated.fontWeight)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("19:22")
                                .font(.platform(family.platformFont(size: 24, weight: family.isSingleWeight ? .bold : .semibold)))
                                .foregroundStyle(Palette.textPrimary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.55)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(l10n.fontFamilyName(family))
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(Palette.textPrimary)
                                    .lineLimit(1)
                                Text(l10n.fontFamilyTagline(family))
                                    .font(.caption2)
                                    .foregroundStyle(Palette.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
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
                    .accessibilityLabel("\(l10n.fontFamilyName(family)), \(l10n.fontFamilyTagline(family))")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    // MARK: - Weight

    private func weightCard(_ preferences: ClockPreferences, l10n: L10n) -> some View {
        let weights = preferences.availableFontWeights
        let name = activeFontName(preferences, l10n: l10n)
        return SectionCard(l10n.weight) {
            PillSegmented(
                options: weights,
                label: { l10n.fontWeightName($0) },
                selection: Binding(
                    get: { preferences.fontWeight },
                    set: { newValue in
                        store.updateAppearance { $0.fontWeight = newValue }
                    }
                )
            )
            if weights.count == 1 {
                Text(preferences.customFontFamily == nil && preferences.fontFamily == .dinAlternate
                     ? l10n.dinSingleWeightNote(name)
                     : l10n.singleWeightNote(name))
                    .font(.caption)
                    .foregroundStyle(Palette.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            } else if weights.count < ClockFontWeight.allCases.count {
                Text(l10n.partialWeightsNote(name))
                    .font(.caption)
                    .foregroundStyle(Palette.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Size & tracking

    private func sizeCard(_ preferences: ClockPreferences, l10n: L10n) -> some View {
        SectionCard(l10n.sizeAndTracking) {
            SliderRow(
                title: l10n.fontSize,
                valueText: l10n.pointValue(preferences.fontSize),
                value: store.appearanceBinding(\.fontSize),
                range: ClockLimits.fontSize,
                step: 1
            )
            SliderRow(
                title: l10n.tracking,
                valueText: l10n.trackingValue(preferences.letterSpacing),
                value: store.appearanceBinding(\.letterSpacing),
                range: ClockLimits.letterSpacing,
                step: 0.1
            )
            Text(l10n.iosSizeHint)
                .font(.caption)
                .foregroundStyle(Palette.textTertiary)
        }
    }

    // MARK: - System fonts

    private func systemFontCard(_ preferences: ClockPreferences, l10n: L10n) -> some View {
        let recents = store.recentSystemFonts
        return SectionCard(l10n.systemFontTitle, subtitle: l10n.iosSystemFontSubtitle) {
            if let custom = preferences.customFontFamily {
                HStack(spacing: 12) {
                    Text("19:22")
                        .font(.platform(SystemFontCatalog.platformFont(family: custom, size: 22, weight: preferences.fontWeight)))
                        .foregroundStyle(Palette.textPrimary)
                        .lineLimit(1)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(custom)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Palette.textPrimary)
                            .lineLimit(1)
                        Text(l10n.systemFontSelected)
                            .font(.caption)
                            .foregroundStyle(Palette.textSecondary)
                    }
                    Spacer(minLength: 8)
                    Button(l10n.changeFont) { showFontPicker = true }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.accentText)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Palette.fieldBg)
                )
                Button {
                    store.clearSystemFont()
                } label: {
                    Label(l10n.iosUseCuratedFonts, systemImage: "arrow.uturn.backward")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.accentText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    showFontPicker = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "character.cursor.ibeam")
                            .foregroundStyle(Palette.accentText)
                        Text(l10n.chooseFont)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Palette.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Palette.textTertiary)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Palette.fieldBg)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            if !recents.isEmpty {
                Text(l10n.recentFonts)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.textTertiary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(recents, id: \.self) { family in
                            let isActive = preferences.customFontFamily == family
                            Button {
                                store.selectSystemFont(family)
                            } label: {
                                Text(family)
                                    .font(.platform(SystemFontCatalog.platformFont(family: family, size: 15, weight: .regular)))
                                    .foregroundStyle(isActive ? Palette.onAccent : Palette.textPrimary)
                                    .lineLimit(1)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule().fill(isActive ? Palette.accent : Palette.fieldBg)
                                    )
                                    .overlay(
                                        Capsule().strokeBorder(isActive ? Color.clear : Palette.fieldBorder, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) {
                                    store.removeRecentFont(family)
                                } label: {
                                    Label(l10n.removeRecentFont, systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
                Text(l10n.iosRecentFontsHint)
                    .font(.caption2)
                    .foregroundStyle(Palette.textTertiary)
            }
        }
    }
}
