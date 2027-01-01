import SwiftUI

/// This week day by day, the last eight weeks, the numbers, the month, and this week against earlier ones.
struct WeekReport: View {
    let items: [ProgressItem]
    let today: Day

    private var records: [HabitRecord] { items.map(\.record) }

    var body: some View {
        let first = records.map(\.created).min() ?? today
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            thisWeek
            EightWeeks(weeks: StreakMath.weeks(records, today: today, count: 8), ink: ink)
            numbers
            MonthDots(level: { StreakMath.summary(records, on: $0).share }, ink: ink, today: today, first: first)
                .card()
            OwnWeeks(items: items, today: today)
        }
    }

    /// One habit shows in its own ink, several in the dark one.
    private var ink: Color { items.count == 1 ? items[0].habit.color.ink : Theme.ink }

    private var thisWeek: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("This week")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                ForEach(Weekdays.weekOrder, id: \.self) { weekday in
                    Text(Weekdays.letter(weekday))
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(weekday == today.weekday ? Theme.accent : Theme.secondary)
                        .frame(width: WeekLine.step)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityHidden(true)
            ForEach(items) { WeekLine(item: $0, today: today) }
        }
        .card()
    }

    private var numbers: some View {
        let stats = records.map { StreakMath.stats(for: $0, today: today) }
        let days = stats.map(\.total).reduce(0, +)
        let prints = records.map { InkMath.finished(InkMath.total($0, through: today)) }.reduce(0, +)
        return NumberGrid(numbers: [
            (days == 1 ? "Day done" : "Days done", days.formatted()),
            (prints == 1 ? "Finished print" : "Finished prints", prints.formatted()),
            ("Best run", (stats.map(\.bestStreak).max() ?? 0).formatted()),
            (items.count == 1 ? "Full days" : "Days with all done", StreakMath.fullDays(records, today: today).formatted()),
        ])
    }
}
