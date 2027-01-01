import SwiftUI

/// One month: every day for all habits together, then how much of the month each habit got.
struct MonthReport: View {
    let items: [ProgressItem]
    let today: Day

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var back = 0

    var body: some View {
        let month = today.month(after: -back)
        let end = month + month.daysInMonth - 1
        let first = items.map(\.record.created).min() ?? today
        let tallies = items.map { ($0, StreakMath.tally($0.record, from: month, to: end, today: today)) }
        let due = tallies.map(\.1.due).reduce(0, +)
        let done = tallies.map(\.1.done).reduce(0, +)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text(month.start, format: .dateTime.month(.wide).year())
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    Text("\(done.formatted()) of \(due.formatted()) days done")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText(value: Double(done)))
                }
                Spacer(minLength: 0)
                CircleIconButton(symbol: "chevron.left", label: "Month before") { move(1) }
                    .disabled(month <= first.startOfMonth)
                CircleIconButton(symbol: "chevron.right", label: "Month after") { move(-1) }
                    .disabled(back == 0)
            }
            ForEach(tallies, id: \.0.id) { item, tally in
                MonthLine(item: item, tally: tally, month: month, today: today)
            }
        }
    }

    private func move(_ months: Int) {
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { back += months }
    }
}

/// One habit in a month: its share in words, and a dot for each day.
private struct MonthLine: View {
    let item: ProgressItem
    let tally: DaySummary
    let month: Day
    let today: Day

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                StampIcon(icon: item.habit.icon, ink: item.habit.color)
                Text(item.habit.name)
                    .font(Theme.Typeface.name)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Spacer(minLength: 0)
                Text(tally.share?.formatted(.percent.precision(.fractionLength(0))) ?? "No days yet")
                    .font(Theme.Typeface.name)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 16), spacing: 4) {
                ForEach(0..<month.daysInMonth, id: \.self) { index in
                    LevelDot(level: item.record.level(month + index), ink: item.habit.color.ink, size: 16, isFuture: month + index > today)
                }
            }
        }
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.habit.name)
        .accessibilityValue("\(tally.done) of \(tally.due) days done")
    }
}
