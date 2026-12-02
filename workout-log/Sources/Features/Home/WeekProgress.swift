import Foundation

/// This week's training days and the line under the ring.
struct WeekProgress {
    let days: [Bool]
    let goal: Int

    init(workouts: [Workout], goal: Int, now: Date = .now) {
        let start = DateMath.startOfWeek(now)
        var days = Array(repeating: false, count: 7)
        for workout in workouts where workout.finishedAt != nil && workout.startedAt >= start {
            days[DateMath.weekdayIndex(workout.startedAt)] = true
        }
        self.days = days
        self.goal = goal
    }

    var count: Int { days.count(where: \.self) }

    func status(upNext: Routine?) -> String {
        let remaining = goal - count
        if remaining <= 0 { return "Week done. Anything extra is a bonus." }
        if let upNext { return "\(remaining) to go this week, \(upNext.name) is up next" }
        return "\(remaining) to go this week"
    }

    /// "1 Dec – 7 Dec".
    static func rangeLabel(now: Date = .now) -> String {
        let start = DateMath.startOfWeek(now)
        let end = DateMath.adding(days: 6, to: start)
        return "\(Formats.shortDate(start)) – \(Formats.shortDate(end))"
    }
}
