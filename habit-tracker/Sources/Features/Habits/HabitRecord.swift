import Foundation

/// A plain copy of one habit for the maths, so the maths needs no SwiftData.
nonisolated struct HabitRecord: Identifiable, Sendable {
    let id: UUID
    /// When the habit is and was due.
    let schedule: HabitSchedule
    /// Days before this one do not count against the streak.
    let created: Day
    /// Days on which the goal was met.
    let done: Set<Day>
    /// Days that were skipped: not due, so they neither count nor break a streak.
    let skipped: Set<Day>
    /// How much of its goal each day reached, 0 to 1. This is the day's ink.
    let share: [Day: Double]

    func isDue(_ day: Day) -> Bool {
        day >= created && schedule.isDue(day) && !skipped.contains(day)
    }

    func isDone(_ day: Day) -> Bool {
        done.contains(day)
    }

    /// For a dot in a calendar: how much was done, or nil when the day was not due and has no ink.
    func level(_ day: Day) -> Double? {
        if let share = share[day], share > 0 { return share }
        return isDue(day) ? 0 : nil
    }
}
