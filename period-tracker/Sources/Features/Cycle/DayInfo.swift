import Foundation

/// What the calendar draws for one day.
struct DayInfo: Equatable, Sendable {
    var isLoggedPeriod = false
    var isPredictedPeriod = false
    var isFertile = false
    var isOvulation = false
    /// 1-based day of the cycle, when the day falls in a known or predicted cycle.
    var cycleDay: Int?
    var phase: CyclePhase?
    var chance: FertilityChance = .low
}
