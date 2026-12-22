import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

struct ColorEditTarget: Identifiable {
    let id = UUID()
    let slot: ClockColorSlot
    let initial: RGBAColor
}

/// RGB / hex editor for a custom text or background color. Partial input never
/// jumps the preview: colors only update once a complete valid value is typed.
struct ColorEditorSheet: View {
    let slot: ClockColorSlot
    let l10n: L10n
    let onCommit: (RGBAColor) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var color: RGBAColor
    @State private var hexText: String
    @State private var redText: String
    @State private var greenText: String
    @State private var blueText: String

    init(slot: ClockColorSlot, initial: RGBAColor, l10n: L10n, onCommit: @escaping (RGBAColor) -> Void) {
        self.slot = slot
        self.l10n = l10n
        self.onCommit = onCommit
        _color = State(initialValue: initial)
        _hexText = State(initialValue: initial.hexString)
        _redText = State(initialValue: Self.channel(initial.red))
        _greenText = State(initialValue: Self.channel(initial.green))
        _blueText = State(initialValue: Self.channel(initial.blue))
    }

    private static func channel(_ value: Double) -> String {
        "\(Int((value * 255).rounded()))"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    previewCard
                    editorCard
                    Text(l10n.rgbHint)
                        .font(.footnote)
                        .foregroundStyle(Palette.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(16)
            }
            .background(Palette.contentBg.ignoresSafeArea())
            .navigationTitle(l10n.iosColorEditorTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) {
                        onCommit(color)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .onChange(of: hexText) { _, newValue in
            guard let parsed = RGBInput.exactColor(hex: newValue) else { return }
            if parsed.hexString != color.hexString {
                color = parsed
                redText = Self.channel(parsed.red)
                greenText = Self.channel(parsed.green)
                blueText = Self.channel(parsed.blue)
            }
        }
        .onChange(of: redText) { _, _ in syncFromChannels() }
        .onChange(of: greenText) { _, _ in syncFromChannels() }
        .onChange(of: blueText) { _, _ in syncFromChannels() }
    }

    private func syncFromChannels() {
        guard let parsed = RGBInput.color(red: redText, green: greenText, blue: blueText) else { return }
        if parsed.hexString != color.hexString {
            color = parsed
            hexText = parsed.hexString
        }
    }

    private var previewCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(color.color)
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
            Text(color.hexString)
                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                .foregroundStyle(color.isDark ? Color.white : Color.black)
        }
        .frame(height: 132)
    }

    private var editorCard: some View {
        SectionCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("HEX")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.textTertiary)
                field(text: $hexText, placeholder: "#RRGGBB")
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
            }
            HStack(spacing: 10) {
                channelField("R", text: $redText)
                channelField("G", text: $greenText)
                channelField("B", text: $blueText)
            }
        }
    }

    private func channelField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Palette.textTertiary)
            field(text: text, placeholder: "0")
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
        }
    }

    private func field(text: Binding<String>, placeholder: String) -> some View {
        TextField(placeholder, text: text)
            .font(.system(.body, design: .monospaced))
            .foregroundStyle(Palette.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Palette.fieldBg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Palette.fieldBorder, lineWidth: 1)
            )
    }
}
