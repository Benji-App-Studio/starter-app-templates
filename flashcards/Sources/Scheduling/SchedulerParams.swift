import Foundation

/// SM-2 numbers per preset. Intervals are in days.
nonisolated struct SchedulerParams: Sendable {
    let startEase: Double
    let firstInterval: Double
    let secondInterval: Double
    /// Multiplies every grown interval; below 1 means more frequent reviews.
    let intervalModifier: Double
    let maxInterval: Double
    /// How soon a missed card comes back, in minutes.
    let relearnMinutes: Double
    /// Ease lost on a miss.
    let lapsePenalty: Double

    static let minEase = 1.3

    static func `for`(_ algorithm: Algorithm) -> SchedulerParams {
        switch algorithm {
        case .fast:
            SchedulerParams(startEase: 2.0, firstInterval: 0.5, secondInterval: 1, intervalModifier: 0.6,
                            maxInterval: 14, relearnMinutes: 1, lapsePenalty: 0.15)
        case .general:
            SchedulerParams(startEase: 2.5, firstInterval: 1, secondInterval: 6, intervalModifier: 1,
                            maxInterval: 365, relearnMinutes: 10, lapsePenalty: 0.2)
        case .language:
            SchedulerParams(startEase: 2.3, firstInterval: 1, secondInterval: 4, intervalModifier: 0.85,
                            maxInterval: 180, relearnMinutes: 5, lapsePenalty: 0.2)
        case .medical:
            SchedulerParams(startEase: 2.2, firstInterval: 1, secondInterval: 3, intervalModifier: 0.8,
                            maxInterval: 120, relearnMinutes: 5, lapsePenalty: 0.3)
        }
    }
}
