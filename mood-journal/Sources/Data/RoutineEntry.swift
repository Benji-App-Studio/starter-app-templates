import Foundation

/// One task on one day: how many times it is done and whether it was skipped.
struct RoutineEntry: Identifiable {
    let task: RoutineTask
    let done: Int
    let skipped: Bool

    var id: UUID { task.id }
    var isDone: Bool { done >= task.timesPerDay }
    /// Done or skipped: nothing left to do today.
    var isSettled: Bool { isDone || skipped }
}
