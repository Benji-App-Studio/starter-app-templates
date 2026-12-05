import Foundation

/// Turns the tasks of one day into timeline rows: tasks in time order, free time between them,
/// and a "now" row in place of the free time the current minute falls in (today only).
enum DayPlan {
    static func tasks(_ all: [PlannerTask], on day: Date) -> [PlannerTask] {
        all.filter { $0.occurs(on: day) }
            .sorted { ($0.startMinute, $0.createdAt) < ($1.startMinute, $1.createdAt) }
    }

    static func items(for tasks: [PlannerTask], day: Date, now: Date) -> [TimelineItem] {
        let isToday = PlanDay.start(day) == PlanDay.start(now)
        let nowMinute = PlanDay.minuteOfDay(now)
        var rows: [TimelineItem] = []
        if isToday, let first = tasks.first, nowMinute < first.startMinute {
            rows.append(.now(minute: nowMinute, nextStart: first.startMinute))
        }
        var latestEnd = 0
        for (index, task) in tasks.enumerated() {
            rows.append(.task(task))
            latestEnd = max(latestEnd, task.endMinute)
            guard index + 1 < tasks.count else { continue }
            let next = tasks[index + 1]
            guard next.startMinute > latestEnd else { continue }
            if isToday, nowMinute >= latestEnd, nowMinute < next.startMinute {
                rows.append(.now(minute: nowMinute, nextStart: next.startMinute))
            } else {
                rows.append(.gap(start: latestEnd, end: next.startMinute))
            }
        }
        if isToday, !tasks.isEmpty, nowMinute >= latestEnd {
            rows.append(.now(minute: nowMinute, nextStart: nil))
        }
        return rows
    }

    /// Up to four colors for the dots under a day in the week strip.
    static func dots(_ all: [PlannerTask], on day: Date) -> [TaskColor] {
        Array(tasks(all, on: day).map(\.color).prefix(4))
    }
}
