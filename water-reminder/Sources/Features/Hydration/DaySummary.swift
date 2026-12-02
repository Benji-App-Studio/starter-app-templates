import Foundation

/// One day's total against the goal that applied that day.
struct DaySummary: Identifiable, Equatable {
    var id: String { day }
    let day: String
    let totalMl: Int
    let goalMl: Int

    var reached: Bool { totalMl >= goalMl }

    /// How full the day's glass got, capped at full.
    var fraction: Double {
        goalMl > 0 ? min(1, Double(totalMl) / Double(goalMl)) : 0
    }
}
