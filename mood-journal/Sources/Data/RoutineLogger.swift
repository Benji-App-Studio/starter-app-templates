import Foundation
import SwiftData

/// Writes the per-day log a task keeps: check-offs and skips.
enum RoutineLogger {
    static func log(for task: RoutineTask, on day: Date, in context: ModelContext) -> RoutineLog {
        let start = DayMath.start(day)
        let id = task.id
        let descriptor = FetchDescriptor<RoutineLog>(predicate: #Predicate { $0.taskID == id && $0.day == start })
        if let existing = try? context.fetch(descriptor).first { return existing }
        let log = RoutineLog(taskID: id, day: start)
        context.insert(log)
        return log
    }

    /// One more check-off, up to the task's times per day. Clears a skip.
    static func checkOff(_ task: RoutineTask, on day: Date = .now, in context: ModelContext) {
        let log = log(for: task, on: day, in: context)
        log.count = min(log.count + 1, task.timesPerDay)
        log.skipped = false
        try? context.save()
    }

    /// Undoes a finished check-off task for the day.
    static func clear(_ task: RoutineTask, on day: Date = .now, in context: ModelContext) {
        log(for: task, on: day, in: context).count = 0
        try? context.save()
    }

    static func toggleSkip(_ task: RoutineTask, on day: Date, in context: ModelContext) {
        let log = log(for: task, on: day, in: context)
        log.skipped.toggle()
        try? context.save()
    }

    /// Removes a task and its logs. Past entries made through it (moods, journals) stay.
    static func delete(_ task: RoutineTask, in context: ModelContext) {
        let id = task.id
        try? context.delete(model: RoutineLog.self, where: #Predicate { $0.taskID == id })
        context.delete(task)
        try? context.save()
    }
}
