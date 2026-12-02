import SwiftUI

/// The board itself: a row of pegs per habit across last week and this one, Monday first, a peg
/// seated wherever a habit was done, an open hole where a due day was missed, a pinhole where it
/// was not due, today outlined in the streak color. With no habits the frame still prints its days
/// and three empty rows, so the shape of the board is there before anything is on it.
struct HabitPegboard: View {
    let habits: [Habit]
    let records: [HabitRecord]
    let today: Date

    /// Empty rows drawn while there are no habits yet.
    private static let ghostRows = 3

    var body: some View {
        let days = PegState.weekDays(around: today, extraWeeks: 1)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Text("Last two weeks")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .layoutPriority(1)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.xs)
                Text(tally(days: days))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            VStack(spacing: Theme.Spacing.xs) {
                PegboardRow(days: days) { date in
                    Text(Weekdays.letter(DayMath.weekday(date)))
                        .font(DayMath.daysBetween(date, today) == 0 ? Theme.Typeface.axisStrong : Theme.Typeface.axis)
                        .foregroundStyle(DayMath.daysBetween(date, today) == 0 ? Theme.ink : Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                } symbol: {
                    Color.clear
                }

                if habits.isEmpty {
                    ForEach(0..<Self.ghostRows, id: \.self) { _ in
                        PegboardRow(days: days) { _ in
                            Peg(state: .off)
                        } symbol: {
                            Circle()
                                .strokeBorder(Theme.track, style: StrokeStyle(lineWidth: Theme.Line.mark, dash: Theme.Line.socketDash))
                                .padding(Theme.Spacing.xxs)
                        }
                    }
                } else {
                    ForEach(Array(zip(habits, records)), id: \.0.id) { habit, record in
                        PegboardRow(days: days) { date in
                            Peg(
                                state: PegState.of(record, on: date, today: today),
                                isToday: DayMath.daysBetween(date, today) == 0,
                                isRaised: true
                            )
                        } symbol: {
                            Image(systemName: habit.symbol)
                                .font(.footnote)
                                .foregroundStyle(Theme.accent)
                        }
                    }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .key()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last two weeks")
        .accessibilityValue(summary(days: days))
    }

    /// Due days so far in the two weeks, and how many were done.
    private func counts(_ record: HabitRecord, days: [Date]) -> (done: Int, due: Int) {
        let past = days.filter { DayMath.daysBetween($0, today) >= 0 }
        let due = past.count { StreakMath.isScheduled(record, on: $0) }
        let done = past.count { StreakMath.isScheduled(record, on: $0) && StreakMath.isDone(record, on: $0) }
        return (done, due)
    }

    private func tally(days: [Date]) -> String {
        guard !habits.isEmpty else { return "No habits yet" }
        let totals = records.map { counts($0, days: days) }
        let done = totals.reduce(0) { $0 + $1.done }
        let due = totals.reduce(0) { $0 + $1.due }
        return due == 0 ? "Nothing due yet" : "\(done) of \(due) done"
    }

    private func summary(days: [Date]) -> String {
        guard !habits.isEmpty else { return "No habits yet. Each habit you add gets a row." }
        return zip(habits, records).map { habit, record in
            let count = counts(record, days: days)
            return count.due == 0 ? "\(habit.name), nothing due yet" : "\(habit.name), \(count.done) of \(count.due) due days done"
        }
        .joined(separator: ". ")
    }
}
