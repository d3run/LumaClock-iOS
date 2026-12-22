import SwiftUI
#if canImport(LumaClockCore)
import LumaClockCore
import LumaClockUI
#endif

/// Hour system and what the clock shows: seconds, colon blink, date and weekday.
struct TimeTabView: View {
    @EnvironmentObject private var store: ClockStore

    var body: some View {
        let l10n = L10n(store.preferences.language)
        let preferences = store.preferences
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    LivePreviewStrip()
                    SectionCard(l10n.timeFormat) {
                        ChoiceCard(
                            title: l10n.format24,
                            subtitle: l10n.iosFormat24Description,
                            isSelected: preferences.use24Hour
                        ) {
                            store.updateTiming { $0.use24Hour = true }
                        }
                        ChoiceCard(
                            title: l10n.format12,
                            subtitle: l10n.iosFormat12Description,
                            isSelected: !preferences.use24Hour
                        ) {
                            store.updateTiming { $0.use24Hour = false }
                        }
                    }
                    SectionCard(l10n.whatToShow) {
                        ToggleRow(
                            title: l10n.showSeconds,
                            subtitle: l10n.showSecondsSubtitle,
                            isOn: store.timingBinding(\.showSeconds)
                        )
                        divider
                        ToggleRow(
                            title: l10n.blinkColon,
                            subtitle: l10n.blinkColonSubtitle,
                            isOn: store.timingBinding(\.blinkColon)
                        )
                        divider
                        ToggleRow(
                            title: l10n.showDate,
                            subtitle: l10n.showDateSubtitle,
                            isOn: store.timingBinding(\.showDate)
                        )
                        divider
                        ToggleRow(
                            title: l10n.showWeekday,
                            subtitle: l10n.showWeekdaySubtitle,
                            isOn: store.timingBinding(\.showWeekday)
                        )
                        .disabled(!preferences.showDate)
                        .opacity(preferences.showDate ? 1 : 0.45)
                    }
                    Text(l10n.iosTimeHint)
                        .font(.footnote)
                        .foregroundStyle(Palette.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Palette.contentBg.ignoresSafeArea())
            .navigationTitle(l10n.tabTime)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Palette.separator)
            .frame(height: 1)
    }
}
