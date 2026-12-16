import Foundation
import SwiftData

/// The tasks onboarding leaves on the timeline: Rise and Shine at the wake time, the first task,
/// Wind Down at bedtime, and a short checklist for getting to know the app.
enum FirstPlan {
    static func create(in context: ModelContext, day: Date, wake: Int, bed: Int,
                       first: TaskDraft?, alerts: [TaskAlert]) {
        // Running onboarding again (Reset onboarding) moves the existing routines instead of adding copies.
        let existing = (try? context.fetch(FetchDescriptor<PlannerTask>())) ?? []
        let rise = routine(.rise, title: "Rise and Shine", symbol: "alarm.fill", color: .coral,
                           minute: wake, alerts: alerts, existing: existing, in: context)
        // Planning today after waking up: the summary shows Rise and Shine as done, so it is.
        if PlanDay.start(day) == PlanDay.today && wake <= PlanDay.minuteOfDay(.now) {
            rise.setDone(true, on: PlanDay.today)
        }
        _ = routine(.windDown, title: "Wind Down", symbol: "moon.fill", color: .indigo,
                minute: bed, alerts: alerts, existing: existing, in: context)

        if !existing.contains(where: { $0.title == "Get started with Dayline" }) {
            let guide = PlannerTask(title: "Get started with Dayline", symbol: "sparkles", color: .teal,
                                    day: day, startMinute: min(wake + 15, bed - 30), duration: 15)
            guide.subtasks = [
                Subtask(title: "Tap a task to see its details"),
                Subtask(title: "Add a task with the + button"),
                Subtask(title: "Drop a to-do in the Inbox"),
                Subtask(title: "Pick your app color in Settings"),
            ]
            context.insert(guide)
        }

        if let first {
            let task = first.makeTask()
            task.day = PlanDay.start(day)
            context.insert(task)
        }
        try? context.save()
    }

    private static func routine(_ anchor: TaskAnchor, title: String, symbol: String, color: TaskColor,
                                minute: Int, alerts: [TaskAlert], existing: [PlannerTask],
                                in context: ModelContext) -> PlannerTask {
        if let task = existing.first(where: { $0.anchor == anchor }) {
            task.startMinute = minute
            return task
        }
        let task = PlannerTask(title: title, symbol: symbol, color: color,
                               day: PlanDay.today, startMinute: minute, duration: 0)
        task.repeatRule = .daily
        task.anchor = anchor
        task.alerts = alerts
        context.insert(task)
        return task
    }
}
