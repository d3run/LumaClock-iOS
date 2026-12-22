import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// Names the current look and stores it as a reusable saved style.
struct SaveStyleSheet: View {
    let l10n: L10n
    let suggestedName: String
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @FocusState private var focused: Bool

    init(l10n: L10n, suggestedName: String, onSave: @escaping (String) -> Void) {
        self.l10n = l10n
        self.suggestedName = suggestedName
        self.onSave = onSave
        _name = State(initialValue: suggestedName)
    }

    private var trimmed: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text(l10n.styleEditorHint)
                    .font(.footnote)
                    .foregroundStyle(Palette.textSecondary)
                TextField(l10n.styleNamePlaceholder, text: $name)
                    .font(.body)
                    .foregroundStyle(Palette.textPrimary)
                    .focused($focused)
                    .submitLabel(.done)
                    .onSubmit { save() }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 11)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Palette.fieldBg)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Palette.fieldBorder, lineWidth: 1)
                    )
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(Palette.contentBg.ignoresSafeArea())
            .navigationTitle(l10n.saveCurrentStyle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.save) { save() }
                        .fontWeight(.semibold)
                        .disabled(trimmed.isEmpty)
                }
            }
        }
        .presentationDetents([.height(240)])
        .presentationDragIndicator(.visible)
        .onAppear { focused = true }
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        onSave(trimmed)
        dismiss()
    }
}
