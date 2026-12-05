import Foundation
import SwiftData

/// The tasks onboarding leaves on the timeline: Rise and Shine at the wake time, the first task,
/// Wind Down at bedtime, and a short checklist for getting to know the app.
enum FirstPlan {
    static func create(in context: ModelContext, day: Date, wake: Int, bed: Int,
                       first: TaskDraft?, alerts: [TaskAlert]) {
        let rise = PlannerTask(title: "Rise and Shine", symbol: "alarm.fill", color: .apricot,
                               day: PlanDay.today, startMinute: wake, duration: 0)
        rise.repeatRule = .daily
        rise.anchor = .rise
        rise.alerts = alerts
        context.insert(rise)

        let wind = PlannerTask(title: "Wind Down", symbol: "moon.fill", color: .indigo,
                               day: PlanDay.today, startMinute: bed, duration: 0)
        wind.repeatRule = .daily
        wind.anchor = .windDown
        wind.alerts = alerts
        context.insert(wind)

        let guideStart = min(wake + 15, bed - 30)
        let guide = PlannerTask(title: "Get started with Dayline", symbol: "sparkles", color: .teal,
                                day: day, startMinute: guideStart, duration: 15)
        guide.subtasks = [
            Subtask(title: "Tap a task to see its details"),
            Subtask(title: "Add a task with the + button"),
            Subtask(title: "Drop a to-do in the Inbox"),
            Subtask(title: "Pick your app color in Settings"),
        ]
        context.insert(guide)

        if let first {
            let task = first.makeTask()
            task.day = PlanDay.start(day)
            context.insert(task)
        }
        try? context.save()
    }
}
