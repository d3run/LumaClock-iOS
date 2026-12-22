import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// Colors, background treatment and light/shadow sliders.
struct AppearanceTabView: View {
    @EnvironmentObject private var store: ClockStore
    @State private var editTarget: ColorEditTarget?

    var body: some View {
        let l10n = L10n(store.preferences.language)
        let preferences = store.preferences
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    LivePreviewStrip()
                    textColorCard(preferences, l10n: l10n)
                    backgroundCard(preferences, l10n: l10n)
                    lightCard(preferences, l10n: l10n)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Palette.contentBg.ignoresSafeArea())
            .navigationTitle(l10n.tabAppearance)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $editTarget) { target in
                ColorEditorSheet(slot: target.slot, initial: target.initial, l10n: l10n) { color in
                    switch target.slot {
                    case .text:
                        store.updateAppearance { $0.textColor = color }
                    case .background:
                        store.updateAppearance { $0.backgroundColor = color }
                    }
                    store.rememberRecentColor(color, for: target.slot)
                }
            }
        }
    }

    private func textColorCard(_ preferences: ClockPreferences, l10n: L10n) -> some View {
        SectionCard(l10n.textColor, subtitle: l10n.iosTextColorHint) {
            SwatchGrid(
                slot: .text,
                selected: preferences.textColor,
                recents: preferences.recentTextColors,
                l10n: l10n,
                onSelect: { color in
                    store.updateAppearance { $0.textColor = color }
                },
                onCustom: {
                    editTarget = ColorEditTarget(slot: .text, initial: preferences.textColor)
                },
                onRemoveRecent: { color in
                    store.removeRecentColor(color, for: .text)
                }
            )
        }
    }

    private func backgroundCard(_ preferences: ClockPreferences, l10n: L10n) -> some View {
        SectionCard(l10n.background, subtitle: l10n.iosBackgroundHint) {
            PillSegmented(
                options: ClockBackgroundStyle.allCases,
                label: { backgroundStyleName($0, l10n) },
                selection: Binding(
                    get: { store.preferences.backgroundStyle },
                    set: { newValue in
                        store.updateAppearance { $0.backgroundStyle = newValue }
                    }
                )
            )
            if preferences.backgroundStyle == .transparent {
                Text(l10n.transparentHint)
                    .font(.footnote)
                    .foregroundStyle(Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                SwatchGrid(
                    slot: .background,
                    selected: preferences.backgroundColor,
                    recents: preferences.recentBackgroundColors,
                    l10n: l10n,
                    onSelect: { color in
                        store.updateAppearance { $0.backgroundColor = color }
                    },
                    onCustom: {
                        editTarget = ColorEditTarget(slot: .background, initial: preferences.backgroundColor)
                    },
                    onRemoveRecent: { color in
                        store.removeRecentColor(color, for: .background)
                    }
                )
                SliderRow(
                    title: l10n.tintStrength,
                    valueText: l10n.percentValue(preferences.backgroundOpacity),
                    value: store.appearanceBinding(\.backgroundOpacity),
                    range: ClockLimits.backgroundOpacity,
                    step: 0.01
                )
                SliderRow(
                    title: l10n.cornerRadius,
                    valueText: "\(Int(preferences.cornerRadius.rounded())) pt",
                    value: store.appearanceBinding(\.cornerRadius),
                    range: ClockLimits.cornerRadius,
                    step: 1
                )
            }
        }
    }

    private func lightCard(_ preferences: ClockPreferences, l10n: L10n) -> some View {
        SectionCard(l10n.lightAndShadow, subtitle: l10n.lightHint) {
            SliderRow(
                title: l10n.dropShadow,
                valueText: l10n.percentValue(preferences.dropShadow),
                value: store.appearanceBinding(\.dropShadow),
                range: ClockLimits.shadowStrength,
                step: 0.01
            )
            SliderRow(
                title: l10n.glow,
                valueText: l10n.percentValue(preferences.glow),
                value: store.appearanceBinding(\.glow),
                range: ClockLimits.shadowStrength,
                step: 0.01
            )
            Rectangle()
                .fill(Palette.separator)
                .frame(height: 1)
            SliderRow(
                title: l10n.opacity,
                valueText: l10n.percentValue(preferences.clockOpacity),
                value: store.behaviorBinding(\.clockOpacity),
                range: ClockLimits.clockOpacity,
                step: 0.01
            )
            Text(l10n.iosTintHint)
                .font(.caption)
                .foregroundStyle(Palette.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
