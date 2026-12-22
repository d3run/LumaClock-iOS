import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// Language, widget help, app information and resetting to defaults.
struct MoreTabView: View {
    @EnvironmentObject private var store: ClockStore
    @State private var showResetConfirm = false

    var body: some View {
        let l10n = L10n(store.preferences.language)
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    SectionCard(l10n.languageSection, subtitle: l10n.languageSubtitle) {
                        ForEach(AppLanguage.allCases) { language in
                            CheckRow(
                                title: language.displayName,
                                isSelected: store.preferences.language == language
                            ) {
                                store.updateBehavior { $0.language = language }
                            }
                        }
                    }

                    SectionCard(l10n.iosWidgetSection, subtitle: l10n.iosWidgetHint) {
                        EmptyView()
                    }

                    SectionCard {
                        VStack(spacing: 10) {
                            BrandMarkView(size: 68)
                            Text("LumaClock")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(Palette.textPrimary)
                            Text(l10n.versionLabel(AppInfo.version))
                                .font(.caption)
                                .foregroundStyle(Palette.textSecondary)
                            Text(l10n.iosMadeFor)
                                .font(.caption2)
                                .foregroundStyle(Palette.textTertiary)
                            Text(l10n.iosAboutDescription)
                                .font(.footnote)
                                .foregroundStyle(Palette.textSecondary)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                    }

                    SectionCard {
                        Button {
                            showResetConfirm = true
                        } label: {
                            Label(l10n.resetToDefaults, systemImage: "arrow.counterclockwise")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Palette.destructive)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Palette.contentBg.ignoresSafeArea())
            .navigationTitle(l10n.tabMore)
            .navigationBarTitleDisplayMode(.inline)
            .alert(l10n.resetAlertTitle, isPresented: $showResetConfirm) {
                Button(l10n.cancel, role: .cancel) {}
                Button(l10n.reset, role: .destructive) {
                    store.resetToDefaults()
                }
            } message: {
                Text(l10n.iosResetMessage)
            }
        }
    }
}
