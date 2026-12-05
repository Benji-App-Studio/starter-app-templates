import Foundation
import SwiftData

/// The few writes the timeline, inbox and sheets share. Each saves, then rebuilds the alerts.
enum TaskActions {
    static func toggleDone(_ task: PlannerTask, on day: Date?, context: ModelContext) {
        task.setDone(!task.isDone(on: day), on: day)
        save(context)
    }

    static func delete(_ task: PlannerTask, context: ModelContext) {
        context.delete(task)
        save(context)
    }

    /// Moves an inbox task onto a day at the next free quarter hour.
    static func plan(_ task: PlannerTask, on day: Date, context: ModelContext) {
        task.day = PlanDay.start(day)
        task.startMinute = PlanDay.start(day) == PlanDay.today ? PlanDay.nextQuarter : 9 * 60
        task.completedKeys = []
        save(context)
    }

    static func deleteAll(context: ModelContext) {
        try? context.delete(model: PlannerTask.self)
        save(context)
        Reminders.cancelAll()
    }

    static func save(_ context: ModelContext) {
        try? context.save()
        NotificationCenter.default.post(name: .tasksChanged, object: nil)
    }
}

