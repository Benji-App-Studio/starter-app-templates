import Foundation

/// The line under a habit's streak: what keeps it going, or when it starts.
enum StreakCaption {
    static func text(streak: Int, dueToday: Bool, doneToday: Bool, nextDue: Date?) -> String {
        let next = nextDue.map { Weekdays.full(DayMath.weekday($0)) }
        if streak > 0 {
            if doneToday { return "Done today. The streak holds." }
            if dueToday { return "Check off today to keep it going." }
            return next.map { "Next up \($0)." } ?? "Next up soon."
        }
        if dueToday { return "Hold below to start a streak today." }
        return next.map { "Starts \($0)." } ?? "Starts on its next day."
    }
}
