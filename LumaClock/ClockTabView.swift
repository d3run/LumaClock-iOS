import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// The home tab: a live hero preview, curated presets, saved styles, the Live
/// Activity switch and a pointer to Home Screen widgets.
struct ClockTabView: View {
    @EnvironmentObject private var store: ClockStore
    @EnvironmentObject private var liveActivity: LiveActivityController

    @State private var backdrop: PreviewBackdrop?
    @State private var showSaveSheet = false
    @State private var styleToRename: SavedStyle?
    @State private var renameText = ""
    @State private var styleToDelete: SavedStyle?

    private let sampleDate = ClockFormatter.sampleDate()

    var body: some View {
        let l10n = L10n(store.preferences.language)
        let activeBackdrop = backdrop ?? PreviewBackdrop(textIsDark: store.preferences.textColor.isDark)
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    heroCard(activeBackdrop, l10n: l10n)
                    lookSummary(l10n)
                    presetsSection(l10n)
                    savedStylesSection(l10n)
                    liveActivitySection(l10n)
                    widgetSection(l10n)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Palette.contentBg.ignoresSafeArea())
            .navigationTitle("LumaClock")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showSaveSheet) {
                SaveStyleSheet(
                    l10n: l10n,
                    suggestedName: l10n.defaultStyleName(store.savedStyles.count + 1)
                ) { name in
                    store.saveCurrentAsStyle(name: name)
                }
            }
            .alert(
                l10n.renameStyleTitle,
                isPresented: Binding(
                    get: { styleToRename != nil },
                    set: { if !$0 { styleToRename = nil } }
                )
            ) {
                TextField(l10n.styleNamePlaceholder, text: $renameText)
                Button(l10n.cancel, role: .cancel) { styleToRename = nil }
                Button(l10n.save) {
                    if let style = styleToRename {
                        store.renameStyle(id: style.id, to: renameText)
                    }
                    styleToRename = nil
                }
            } message: {
                Text(l10n.styleEditorHint)
            }
            .confirmationDialog(
                l10n.iosDeleteStyleTitle(styleToDelete?.name ?? ""),
                isPresented: Binding(
                    get: { styleToDelete != nil },
                    set: { if !$0 { styleToDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button(l10n.iosDelete, role: .destructive) {
                    if let style = styleToDelete {
                        store.deleteStyle(id: style.id)
                    }
                    styleToDelete = nil
                }
                Button(l10n.cancel, role: .cancel) { styleToDelete = nil }
            } message: {
                Text(l10n.iosDeleteStyleMessage)
            }
        }
    }

    // MARK: - Hero

    private func heroCard(_ activeBackdrop: PreviewBackdrop, l10n: L10n) -> some View {
        ZStack {
            PreviewBackdropView(activeBackdrop)
            LiveClockFace(
                preferences: store.preferences,
                fittedSize: CGSize(width: 310, height: 132)
            )
            .padding(.horizontal, 10)

            VStack {
                HStack {
                    Label(l10n.livePreview, systemImage: "dot.radiowaves.left.and.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(activeBackdrop.labelColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(activeBackdrop.pillBackground))
                    Spacer()
                }
                Spacer()
                HStack {
                    Spacer()
                    backdropToggle(activeBackdrop, l10n: l10n)
                }
            }
            .padding(12)
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Palette.cardBorder, lineWidth: 1)
        )
    }

    private func backdropToggle(_ activeBackdrop: PreviewBackdrop, l10n: L10n) -> some View {
        HStack(spacing: 4) {
            ForEach(PreviewBackdrop.allCases) { item in
                let isActive = item == activeBackdrop
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { backdrop = item }
                } label: {
                    Image(systemName: item.symbolName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(activeBackdrop.labelColor)
                        .frame(width: 32, height: 28)
                        .background(
                            Capsule().fill(isActive ? activeBackdrop.activePillBackground : activeBackdrop.pillBackground)
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.titleText(l10n))
                .accessibilityAddTraits(isActive ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Capsule().fill(activeBackdrop.pillBackground))
    }

    // MARK: - Current look

    private func lookSummary(_ l10n: L10n) -> some View {
        let preferences = store.preferences
        return SectionCard(l10n.iosCurrentLook) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(preferences.textColor.color)
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.14), lineWidth: 1)
                }
                .frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(currentLookName(l10n))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.textPrimary)
                    Text(currentLookDetail(l10n))
                        .font(.caption)
                        .foregroundStyle(Palette.textSecondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private func currentLookName(_ l10n: L10n) -> String {
        if let style = store.activeSavedStyle { return style.name }
        if let preset = store.activePreset { return preset.name(l10n) }
        return l10n.custom
    }

    private func currentLookDetail(_ l10n: L10n) -> String {
        let preferences = store.preferences
        let fontName = preferences.customFontFamily ?? l10n.fontFamilyName(preferences.fontFamily)
        let styleName = backgroundStyleName(preferences.backgroundStyle, l10n)
        return "\(styleName) · \(fontName) · \(l10n.pointValue(preferences.fontSize))"
    }

    // MARK: - Presets

    private func presetsSection(_ l10n: L10n) -> some View {
        SectionCard(l10n.stylePresets) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(ClockPreset.all) { preset in
                        Button {
                            withAnimation(.easeOut(duration: 0.2)) { store.apply(preset) }
                        } label: {
                            StylePreviewCard(
                                preferences: preset.samplePreferences,
                                name: preset.name(l10n),
                                blurb: preset.blurb(l10n),
                                isSelected: store.preferences.presetID == preset.id,
                                width: 148,
                                date: sampleDate
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    // MARK: - Saved styles

    private func savedStylesSection(_ l10n: L10n) -> some View {
        SectionCard(l10n.myStyles, subtitle: l10n.savedStylesHint) {
            if store.savedStyles.isEmpty {
                Text(l10n.iosNoSavedStyles)
                    .font(.footnote)
                    .foregroundStyle(Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(store.savedStyles) { style in
                            Button {
                                withAnimation(.easeOut(duration: 0.2)) { store.apply(style) }
                            } label: {
                                StylePreviewCard(
                                    preferences: style.samplePreferences,
                                    name: style.name,
                                    blurb: style.blurb(l10n),
                                    isSelected: store.preferences.activeStyleID == style.id,
                                    width: 148,
                                    date: sampleDate
                                )
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button {
                                    store.apply(style)
                                } label: {
                                    Label(l10n.iosApply, systemImage: "checkmark.circle")
                                }
                                Button {
                                    store.updateStyle(id: style.id)
                                } label: {
                                    Label(l10n.updateStyle, systemImage: "arrow.triangle.2.circlepath")
                                }
                                Button {
                                    renameText = style.name
                                    styleToRename = style
                                } label: {
                                    Label(l10n.renameStyle, systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    styleToDelete = style
                                } label: {
                                    Label(l10n.deleteStyle, systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
                Text(l10n.savedStylesManageHint)
                    .font(.caption2)
                    .foregroundStyle(Palette.textTertiary)
            }
            Button {
                showSaveSheet = true
            } label: {
                Label(l10n.saveCurrentStyle, systemImage: "square.and.arrow.down")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Palette.accent)
                    )
                    .foregroundStyle(Palette.onAccent)
                    .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Live Activity

    private func liveActivitySection(_ l10n: L10n) -> some View {
        SectionCard(l10n.iosLiveActivity, subtitle: l10n.iosLiveActivitySubtitle) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(liveActivity.isActive ? Palette.success.opacity(0.18) : Palette.fieldBg)
                        .frame(width: 38, height: 38)
                    Image(systemName: "bolt.badge.clock.fill")
                        .font(.subheadline)
                        .foregroundStyle(liveActivity.isActive ? Palette.success : Palette.textSecondary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(liveActivity.isActive ? l10n.iosLiveActivityActive : l10n.iosLiveActivityIdle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.textPrimary)
                    if !liveActivity.isEnabled {
                        Text(l10n.iosLiveActivityUnavailable)
                            .font(.caption)
                            .foregroundStyle(Palette.destructive)
                    }
                }
                Spacer(minLength: 8)
                Button {
                    if liveActivity.isActive {
                        liveActivity.stop()
                    } else {
                        liveActivity.start(with: store.preferences)
                    }
                } label: {
                    Text(liveActivity.isActive ? l10n.iosStopLiveActivity : l10n.iosStartLiveActivity)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(liveActivity.isActive ? Palette.destructive : Palette.onAccent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(liveActivity.isActive ? Palette.destructive.opacity(0.12) : Palette.accent)
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(!liveActivity.isEnabled)
                .opacity(liveActivity.isEnabled ? 1 : 0.45)
            }
        }
    }

    // MARK: - Widgets

    private func widgetSection(_ l10n: L10n) -> some View {
        SectionCard(l10n.iosWidgetSection, subtitle: l10n.iosWidgetHint) {
            HStack(spacing: 18) {
                widgetBadge("square.grid.2x2.fill", caption: l10n.iosHomeScreen)
                widgetBadge("lock.iphone", caption: l10n.iosLockScreen)
                widgetBadge("bolt.badge.clock.fill", caption: l10n.iosLiveActivityBadge)
            }
        }
    }

    private func widgetBadge(_ symbol: String, caption: String) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Palette.fieldBg)
                    .frame(width: 46, height: 46)
                Image(systemName: symbol)
                    .font(.body)
                    .foregroundStyle(Palette.accentText)
            }
            Text(caption)
                .font(.caption2)
                .foregroundStyle(Palette.textSecondary)
        }
    }
}
