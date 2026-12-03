import SwiftUI

/// This year, one row per habit: its rate, current streak and the year of dots.
struct YearlyReport: View {
    let habits: [Habit]

    private var start: Date { DayMath.calendar.dateInterval(of: .year, for: .now)?.start ?? .now }

    var body: some View {
        ForEach(habits) { habit in
            let record = habit.record
            let tally = StreakMath.tally(record, from: start, to: .now, today: .now)
            let stats = StreakMath.stats(for: record, today: .now)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(spacing: Theme.Spacing.xs) {
                    HabitIconTile(icon: habit.icon, color: habit.color, size: Theme.Size.moodFaceSmall)
                    Text(habit.name).font(Theme.Typeface.label).foregroundStyle(Theme.ink).lineLimit(1)
                    Spacer()
                    Text(tally.scheduled == 0 ? "0%" : "\(tally.done * 100 / tally.scheduled)%")
                        .font(Theme.Typeface.bodyStrong).foregroundStyle(habit.color.solid)
                    Image("flame").resizable().scaledToFit().frame(width: Theme.Size.flame, height: Theme.Size.flame)
                    Text("\(stats.currentStreak)d").font(Theme.Typeface.captionStrong).foregroundStyle(Theme.streak)
                }
                .monospacedDigit()
                YearGrid(color: habit.color) { StreakMath.isDone(record, on: $0) }
            }
            .card()
        }
    }
}
