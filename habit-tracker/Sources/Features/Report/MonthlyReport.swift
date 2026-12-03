import SwiftUI

/// This month, two cards to a row: each habit's mini calendar, its rate and current streak.
struct MonthlyReport: View {
    let habits: [Habit]

    private var start: Date { DayMath.calendar.dateInterval(of: .month, for: .now)?.start ?? .now }

    var body: some View {
        Text(start.formatted(.dateTime.month(.wide).year()))
            .font(Theme.Typeface.heading)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
            ForEach(habits) { habit in
                let record = habit.record
                let tally = StreakMath.tally(record, from: start, to: .now, today: .now)
                let stats = StreakMath.stats(for: record, today: .now)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(habit.icon).resizable().scaledToFit()
                            .frame(width: Theme.Size.moodFaceSmall, height: Theme.Size.moodFaceSmall)
                        Text(habit.name).font(Theme.Typeface.captionStrong).foregroundStyle(Theme.ink).lineLimit(1)
                    }
                    MonthCalendar(color: habit.color, compact: true) { date in
                        StreakMath.isDone(record, on: date) ? 1 : (StreakMath.isScheduled(record, on: date) ? 0 : nil)
                    }
                    HStack {
                        Text(tally.scheduled == 0 ? "0%" : "\(tally.done * 100 / tally.scheduled)%")
                            .font(Theme.Typeface.bodyStrong).foregroundStyle(habit.color.solid)
                        Spacer()
                        Image("flame").resizable().scaledToFit().frame(width: Theme.Size.flame, height: Theme.Size.flame)
                        Text("\(stats.currentStreak)d").font(Theme.Typeface.captionStrong).foregroundStyle(Theme.streak)
                    }
                    .monospacedDigit()
                }
                .card(padding: Theme.Spacing.sm)
            }
        }
    }
}
