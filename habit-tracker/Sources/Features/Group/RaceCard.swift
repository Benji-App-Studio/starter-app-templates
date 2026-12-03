import SwiftUI

/// One habit in Group: three rows, this week against last week and the best week so far.
struct RaceCard: View {
    let habit: Habit
    /// 0 to 1 as the bars fill in on the first visit.
    var filled = 1.0

    var body: some View {
        let record = habit.record
        let monday = DayMath.monday(of: .now)
        let target = max(habit.daySet.count, 1)
        let rows: [(String, String, Int)] = [
            ("This week", "dot-cheer", StreakMath.doneCount(record, from: monday, to: .now)),
            ("Last week", "dot-smile", StreakMath.doneCount(record, from: DayMath.addDays(monday, -7), to: DayMath.addDays(monday, -1))),
            ("Best week", "dot-proud", StreakMath.bestWeek(record, today: .now)),
        ]
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                HabitIconTile(icon: habit.icon, color: habit.color)
                Text(habit.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 0)
                if rows[0].2 > rows[1].2 {
                    Image(systemName: "hand.thumbsup.fill")
                        .foregroundStyle(Theme.accent)
                        .accessibilityLabel("Ahead of last week")
                }
            }
            ForEach(rows, id: \.0) { row in
                HStack(spacing: Theme.Spacing.sm) {
                    Image(row.1)
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack {
                            Text(row.0).font(Theme.Typeface.label).foregroundStyle(Theme.ink)
                            Spacer()
                            Text("\(row.2)/\(target) days")
                                .font(Theme.Typeface.caption)
                                .monospacedDigit()
                                .foregroundStyle(Theme.secondary)
                        }
                        ProgressBar(value: filled * Double(row.2) / Double(target), color: habit.color.solid)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .card()
    }
}
