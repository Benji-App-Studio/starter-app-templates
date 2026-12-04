import Foundation
import SwiftData

/// What happened to one task on one day: how many times it was done, or that it was skipped.
/// Deleting a task leaves its logs, so past progress (and the streak) stays.
@Model
final class RoutineLog {
    var taskID: UUID = UUID()
    /// Start of the local day.
    var day: Date = Date.now
    var count: Int = 0
    var skipped: Bool = false

    init(taskID: UUID, day: Date, count: Int = 0, skipped: Bool = false) {
        self.taskID = taskID
        self.day = day
        self.count = count
        self.skipped = skipped
    }
}
