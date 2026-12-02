import Foundation

/// Focused minutes and finished sessions for one local calendar day.
struct DailyTotal: Equatable {
    /// Start of the local day.
    let day: Date
    var minutes = 0
    var sessions = 0
    /// Each finished session's length, in the order they ended.
    var lengths: [Int] = []
}
