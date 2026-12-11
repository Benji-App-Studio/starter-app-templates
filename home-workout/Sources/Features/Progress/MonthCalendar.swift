import SwiftUI

/// This month: workout days marked, finished days filled green, missed workout days crossed.
struct MonthCalendar: View {
    let sessions: [WorkoutSession]
    let workoutDays: Set<Int>
    let missed: [Date]

    var body: some View {
        let calendar = Calendar.current
        let done = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) })
        let missedDays = Set(missed)
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(Date.now.formatted(.dateTime.month(.wide).year()))
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xxs), count: 7), spacing: Theme.Spacing.xs) {
                ForEach(Array(weekdayHeaders.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .accessibilityHidden(true)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                    if let day {
                        cell(day, isDone: done.contains(day), isMissed: missedDays.contains(day),
                             isWorkoutDay: workoutDays.contains(calendar.component(.weekday, from: day)))
                    } else {
                        Color.clear.frame(height: 36)
                    }
                }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            HStack(spacing: Theme.Spacing.md) {
                legend(Theme.done, "Done")
                legend(Theme.accentSoft, "Workout day")
                legend(Theme.muted.opacity(0.3), "Missed")
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
        }
        .card()
    }

    private var weekdayHeaders: [String] {
        let symbols = Calendar.current.veryShortWeekdaySymbols
        let first = Calendar.current.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// Leading blanks for the first week, then each day of the month.
    private var cells: [Date?] {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: .now),
              let count = calendar.range(of: .day, in: .month, for: .now)?.count else { return [] }
        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let blanks = (firstWeekday - calendar.firstWeekday + 7) % 7
        let days: [Date?] = (0..<count).map { calendar.date(byAdding: .day, value: $0, to: interval.start) }
        return Array(repeating: nil, count: blanks) + days
    }

    private func cell(_ day: Date, isDone: Bool, isMissed: Bool, isWorkoutDay: Bool) -> some View {
        let isToday = Calendar.current.isDateInToday(day)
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
            .accessibilityLabel("\(day.formatted(date: .complete, time: .omitted))\(isDone ? ", workout done" : isMissed ? ", missed" : "")")
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(text)
        }
    }
}
