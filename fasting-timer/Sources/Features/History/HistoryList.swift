import SwiftUI

/// The stats, the week chart and every finished fast, newest first.
struct HistoryList: View {
    let fasts: [Fast]
    let active: Fast?
    let goalHours: Int
    let now: Date
    let onSelect: (Fast) -> Void

    var body: some View {
        let totals = Totals(fasts: fasts, now: now)
        List {
            Section {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    HistoryStats(streaks: Streaks(fasts: fasts, now: now), totals: totals)
                    WeekChart(
                        days: DayHours.week(fasts: fasts, active: active, now: now),
                        goalHours: goalHours,
                        averageHours: totals.averageHours
                    )
                    // The bars and labels sit in fixed bands; VoiceOver reads the whole week instead.
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                }
                .padding(.vertical, Theme.Spacing.md)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            Section("All fasts") {
                ForEach(fasts) { fast in
                    Button { onSelect(fast) } label: {
                        FastRow(fast: fast, now: now)
                    }
                    .buttonStyle(PressStyle())
                    .listRowBackground(Color.clear)
                    .listRowSeparatorTint(Theme.hairline)
                }
            }
        }
        .listStyle(.plain)
        .textCase(nil)
        .scrollContentBackground(.hidden)
    }
}
