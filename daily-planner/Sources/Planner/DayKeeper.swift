import Foundation
import SwiftData

/// Keeps every row on its own calendar day. Rows saved by an older version get their day key here,
/// and after a change of time zone each `day` moves to the start of the same calendar day again.
enum DayKeeper {
    static func align(_ context: ModelContext) {
        guard let tasks = try? context.fetch(FetchDescriptor<PlannerTask>(predicate: #Predicate { $0.day != nil })) else { return }
        for task in tasks {
            guard let day = task.day else { continue }
            if task.dayKey.isEmpty {
                // Noon, so that a trip between the old version and this one does not move it by a day.
                task.dayKey = PlanDay.key(day.addingTimeInterval(12 * 3600))
                task.day = PlanDay.date(key: task.dayKey)
            } else if let right = PlanDay.date(key: task.dayKey), right != day {
                task.day = right
            }
        }
        if context.hasChanges { try? context.save() }
    }
}
