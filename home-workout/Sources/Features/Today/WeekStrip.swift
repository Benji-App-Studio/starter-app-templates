import SwiftUI

/// This week, one column a day: workout days are marked, finished days get a check.
struct WeekStrip: View {
    let sessions: [WorkoutSession]
    let workoutDays: Set<Int>

    private var days: [Date] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? calendar.startOfDay(for: .now)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        let calendar = Calendar.current
        let done = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) })
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("This week")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(spacing: 0) {
                ForEach(days, id: \.self) { day in
                    let isDone = done.contains(day)
                    let isWorkoutDay = workoutDays.contains(calendar.component(.weekday, from: day))
                    let isToday = calendar.isDateInToday(day)
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.caption.weight(isToday ? .bold : .regular))
                            .foregroundStyle(isToday ? Theme.ink : Theme.secondary)
                        ZStack {
                            Circle()
                                .fill(isDone ? Theme.done : (isWorkoutDay ? Theme.accentSoft : Theme.well))
                            if isDone {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Theme.onAccent)
                            } else {
                                Text(day.formatted(.dateTime.day()))
                                    .font(Theme.Typeface.caption.weight(.semibold))
                                    .foregroundStyle(isWorkoutDay ? Theme.accent : Theme.muted)
                            }
                        }
                        .frame(width: 36, height: 36)
                        .overlay {
                            if isToday { Circle().strokeBorder(Theme.ink, lineWidth: 1.5).padding(-3) }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(label(day, isDone: isDone, isWorkoutDay: isWorkoutDay))
                }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .card()
    }

    private func label(_ day: Date, isDone: Bool, isWorkoutDay: Bool) -> String {
        let name = day.formatted(.dateTime.weekday(.wide))
        if isDone { return "\(name), workout done" }
        return isWorkoutDay ? "\(name), workout day" : "\(name), rest day"
    }
}
