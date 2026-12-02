import Foundation

/// Finished workouts of one Monday-to-Sunday week, for History's week sections.
struct SessionWeek: Identifiable {
    let start: Date
    /// Newest first.
    let workouts: [Workout]
    let isCurrent: Bool

    var id: Date { start }
    var volumeKg: Double { workouts.reduce(0) { $0 + $1.volumeKg } }

    /// Groups workouts (any order) by week, newest week first.
    static func group(_ workouts: [Workout], now: Date = .now) -> [SessionWeek] {
        let thisWeek = DateMath.startOfWeek(now)
        let byWeek = Dictionary(grouping: workouts) { DateMath.startOfWeek($0.startedAt) }
        return byWeek.keys.sorted(by: >).map { start in
            SessionWeek(
                start: start,
                workouts: (byWeek[start] ?? []).sorted { $0.startedAt > $1.startedAt },
                isCurrent: start == thisWeek
            )
        }
    }
}
