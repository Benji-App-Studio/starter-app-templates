import Foundation

/// Volume lifted in one Monday-to-Sunday week.
struct WeekVolume: Identifiable {
    let start: Date
    let volumeKg: Double
    let isCurrent: Bool

    var id: Date { start }

    /// The last `weeks` weeks, oldest first, ending with this week.
    static func recent(_ workouts: [Workout], weeks: Int = 8, now: Date = .now) -> [WeekVolume] {
        let thisWeek = DateMath.startOfWeek(now)
        return (0..<weeks).map { index in
            let start = DateMath.adding(days: -7 * (weeks - 1 - index), to: thisWeek)
            let end = DateMath.adding(days: 7, to: start)
            let volume = workouts
                .filter { $0.finishedAt != nil && $0.startedAt >= start && $0.startedAt < end }
                .reduce(0) { $0 + $1.volumeKg }
            return WeekVolume(start: start, volumeKg: volume, isCurrent: index == weeks - 1)
        }
    }
}
