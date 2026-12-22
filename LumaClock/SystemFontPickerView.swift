import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// Searchable list of every font family installed on the device, each previewed in
/// its own typeface.
struct SystemFontPickerView: View {
    let l10n: L10n
    let selectedFamily: String?
    let onSelect: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        let families = SystemFontCatalog.families(matching: query)
        NavigationStack {
            List {
                Section {
                    if families.isEmpty {
                        Text(l10n.noMatchingFonts(query))
                            .font(.subheadline)
                            .foregroundStyle(Palette.textSecondary)
                            .listRowBackground(Palette.card)
                    } else {
                        ForEach(families, id: \.self) { family in
                            Button {
                                onSelect(family)
                                dismiss()
                            } label: {
                                HStack(spacing: 10) {
                                    Text(family)
                                        .font(.platform(SystemFontCatalog.platformFont(family: family, size: 18, weight: .regular)))
                                        .foregroundStyle(Palette.textPrimary)
                                        .lineLimit(1)
                                    Spacer(minLength: 8)
                                    if family == selectedFamily {
                                        Image(systemName: "checkmark")
                                            .font(.footnote.weight(.semibold))
                                            .foregroundStyle(Palette.accent)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(Palette.card)
                        }
                    }
                } header: {
                    Text(l10n.fontCount(SystemFontCatalog.families.count))
                        .foregroundStyle(Palette.textTertiary)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Palette.contentBg.ignoresSafeArea())
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: l10n.searchFonts)
            .navigationTitle(l10n.fontPickerTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.cancel) { dismiss() }
                }
            }
        }
    }
}
