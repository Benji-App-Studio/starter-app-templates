import SwiftUI

/// The streak on the Goals tab: days in a row, and the last seven days as dots (read, frozen,
/// missed).
struct StreakCard: View {
    let stats: ReadingStats

    private let letters = Calendar.current.veryShortWeekdaySymbols

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "flame.fill")
                    .font(.title)
                    .foregroundStyle(stats.currentStreak > 0 ? Theme.gold : Theme.track)
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(stats.currentStreak)")
                        .font(Theme.Typeface.stat)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Text("Total consecutive reading days")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text("\(stats.longestStreak)")
                        .font(Theme.Typeface.headline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                    Text("Longest")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(-6...0, id: \.self) { offset in
                    let date = DayKey.date(daysFromToday: offset)
                    let day = DayKey.number(for: date)
                    let read = stats.secondsByDay[day] != nil
                    let frozen = stats.frozenDays.contains(day)
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: read ? "checkmark.circle.fill" : frozen ? "snowflake.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(read ? Theme.forest : frozen ? Theme.accent : Theme.track)
                        Text(letters[Calendar.current.component(.weekday, from: date) - 1])
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(offset == 0 ? Theme.ink : Theme.muted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(stats.currentStreak) consecutive reading days, longest \(stats.longestStreak)")
    }
}
