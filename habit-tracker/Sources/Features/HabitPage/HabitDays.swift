import SwiftUI

/// The habit's days: a month to open days from, and the last twelve months.
struct HabitDays: View {
    let record: HabitRecord
    let ink: Color
    let today: Day
    let selected: Day
    let select: (Day) -> Void

    /// The first day with something in it: days logged before the habit was made count too.
    private var first: Day { min(record.created, record.share.keys.min() ?? record.created) }

    private var done: Int { StreakMath.doneCount(record, from: YearDots.start(today), to: today) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            MonthDots(level: record.level, ink: ink, today: today, first: first, selected: selected, select: select)
            Divider().overlay(Theme.hairline)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Last twelve months: \(done == 1 ? "1 day" : "\(done.formatted()) days")")
                    .font(Theme.Typeface.name)
                    .foregroundStyle(Theme.ink)
                YearDots(level: record.level, ink: ink, today: today, summary: "\(done) days done")
            }
        }
        .card()
    }
}
