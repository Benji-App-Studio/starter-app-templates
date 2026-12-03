import Foundation

/// A plain copy of one habit for the streak maths, so the maths needs no SwiftData.
nonisolated struct HabitRecord: Identifiable, Sendable {
    let id: UUID
    /// Scheduled weekdays, 0 = Sunday.
    let days: Set<Int>
    /// Days before this one do not count against the streak.
    let createdDay: Date
    /// Day keys ("YYYY-MM-DD") the goal was met.
    let done: Set<String>
    /// Day keys that were skipped: not due, so they neither count nor break a streak.
    var skipped: Set<String> = []
    /// The value logged per day key, for volume totals.
    var values: [String: Int] = [:]
}
