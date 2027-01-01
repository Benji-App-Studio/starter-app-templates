import SwiftUI

/// The last twelve months, one card for each habit.
struct YearReport: View {
    let items: [ProgressItem]
    let today: Day

    var body: some View {
        let first = YearDots.start(today)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(items) { item in
                let done = StreakMath.doneCount(item.record, from: first, to: today)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    HabitRow(habit: item.habit, detail: done == 1 ? "1 day in twelve months" : "\(done.formatted()) days in twelve months")
                    YearDots(level: item.record.level, ink: item.habit.color.ink, today: today, summary: "\(done) days done")
                }
                .card()
            }
        }
    }
}
