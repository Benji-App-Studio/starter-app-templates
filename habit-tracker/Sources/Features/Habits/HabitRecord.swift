import Foundation

/// A plain copy of one habit for the streak maths, so the maths needs no SwiftData.
nonisolated struct HabitRecord: Identifiable, Sendable {
    let id: UUID
    /// Scheduled weekdays, 0 = Sunday.
    let days: Set<Int>
    /// Days before this one do not count against the streak.
    let createdDay: Date
    /// Day keys ("YYYY-MM-DD") it was checked off.
    let done: Set<String>
}
