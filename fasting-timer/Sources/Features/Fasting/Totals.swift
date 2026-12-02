import Foundation

/// Counts over every finished fast.
struct Totals: Equatable {
    let count: Int
    let completed: Int
    let totalHours: Double
    let averageHours: Double

    init(fasts: [Fast], now: Date) {
        let finished = fasts.filter { !$0.isRunning }
        let totalSeconds = finished.reduce(0) { $0 + $1.duration(at: now) }
        count = finished.count
        completed = finished.count { $0.isGoalReached(at: now) }
        totalHours = totalSeconds / 3600
        averageHours = finished.isEmpty ? 0 : totalSeconds / 3600 / Double(finished.count)
    }
}
