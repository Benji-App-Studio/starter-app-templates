import Foundation
import SwiftData

/// Writes the per-day log a task keeps: check-offs and skips.
enum RoutineLogger {
    /// Breathing started from Home without a task in the routine is logged under this id, so it still
    /// counts for the streak and the plant.
    private static let freeBreathingID = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1))

    private static func log(for id: UUID, on day: Date, in context: ModelContext) -> RoutineLog {
        let start = DayMath.start(day)
        let descriptor = FetchDescriptor<RoutineLog>(predicate: #Predicate { $0.taskID == id && $0.day == start })
        if let existing = try? context.fetch(descriptor).first { return existing }
        let log = RoutineLog(taskID: id, day: start)
        context.insert(log)
        return log
    }

    /// One more check-off, up to the task's times per day. Clears a skip.
    static func checkOff(_ task: RoutineTask, on day: Date, in context: ModelContext) {
        let log = log(for: task.id, on: day, in: context)
        log.count = min(log.count + 1, task.timesPerDay)
        log.skipped = false
        try? context.save()
    }

    static func logFreeBreathing(on day: Date, in context: ModelContext) {
        log(for: freeBreathingID, on: day, in: context).count += 1
        try? context.save()
    }

    /// Undoes a finished check-off task for the day.
    static func clear(_ task: RoutineTask, on day: Date, in context: ModelContext) {
        log(for: task.id, on: day, in: context).count = 0
        try? context.save()
    }

    static func toggleSkip(_ task: RoutineTask, on day: Date, in context: ModelContext) {
        let log = log(for: task.id, on: day, in: context)
        log.skipped.toggle()
        try? context.save()
    }

    /// Removes a task. Its logs stay, so past days and the streak keep what was done.
    static func delete(_ task: RoutineTask, in context: ModelContext) {
        context.delete(task)
        try? context.save()
    }
}
