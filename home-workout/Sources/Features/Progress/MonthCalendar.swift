import SwiftUI

/// This month: workout days marked, finished days filled green, missed workout days crossed.
struct MonthCalendar: View {
    let sessions: [WorkoutSession]
    let workoutDays: Set<Int>
    let missed: [Date]
    let today: Date
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let calendar = Calendar.current
        let done = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) })
        let missedDays = Set(missed)
        // Workout days before the first workout were never planned, so they stay plain.
        let start = min(done.min() ?? today, today)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(today.formatted(.dateTime.month(.wide).year()))
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Grid(horizontalSpacing: Theme.Spacing.xxs, verticalSpacing: Theme.Spacing.xs) {
                GridRow {
                    ForEach(Array(weekdayHeaders.enumerated()), id: \.offset) { _, symbol in
                        Text(symbol)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .frame(maxWidth: .infinity)
                            .accessibilityHidden(true)
                    }
                }
                ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                    GridRow {
                        ForEach(Array(week.enumerated()), id: \.offset) { _, day in
                            if let day {
                                cell(day, isDone: done.contains(day), isMissed: missedDays.contains(day),
                                     isWorkoutDay: day >= start && workoutDays.contains(calendar.component(.weekday, from: day)))
                            } else {
                                Color.clear.frame(maxWidth: .infinity, minHeight: 36)
                            }
                        }
                    }
                }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            // At accessibility sizes the three keys stack, so no word breaks across lines.
            legendLayout {
                legend(Theme.done, "Done")
                legend(Theme.accentSoft, "Workout day")
                legend(Theme.muted.opacity(0.3), "Missed")
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
        }
        .card()
    }

    private var legendLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    private var weekdayHeaders: [String] {
        let symbols = Calendar.current.veryShortWeekdaySymbols
        let first = Calendar.current.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// The month cut into rows of seven, the last row padded with blanks.
    private var weeks: [[Date?]] {
        var all = cells
        while all.count % 7 != 0 { all.append(nil) }
        return stride(from: 0, to: all.count, by: 7).map { Array(all[$0..<$0 + 7]) }
    }

    /// Leading blanks for the first week, then each day of the month.
    private var cells: [Date?] {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: today),
              let count = calendar.range(of: .day, in: .month, for: today)?.count else { return [] }
        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let blanks = (firstWeekday - calendar.firstWeekday + 7) % 7
        let days: [Date?] = (0..<count).map { calendar.date(byAdding: .day, value: $0, to: interval.start) }
        return Array(repeating: nil, count: blanks) + days
    }

    private func cell(_ day: Date, isDone: Bool, isMissed: Bool, isWorkoutDay: Bool) -> some View {
        let isToday = Calendar.current.isDate(day, inSameDayAs: today)
        return Text(day.formatted(.dateTime.day()))
            .font(Theme.Typeface.caption.weight(isToday ? .bold : .regular))
            .strikethrough(isMissed)
            .foregroundStyle(isDone ? Theme.onAccent : (isWorkoutDay ? Theme.ink : Theme.muted))
            .frame(maxWidth: .infinity, minHeight: 36)
            .background {
                Circle()
                    .fill(isDone ? Theme.done : (isMissed ? Theme.muted.opacity(0.3) : (isWorkoutDay ? Theme.accentSoft : .clear)))
                    .frame(width: 34, height: 34)
            }
            .overlay {
                if isToday { Circle().strokeBorder(Theme.ink, lineWidth: 1.5).frame(width: 38, height: 38) }
            }
            .accessibilityLabel("\(day.formatted(date: .complete, time: .omitted))\(isDone ? ", workout done" : isMissed ? ", missed" : isWorkoutDay ? ", workout day" : "")")
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(text)
        }
    }
}
