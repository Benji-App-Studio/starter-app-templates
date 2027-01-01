import Foundation

/// How many habits were due on a day and how many of them were done.
nonisolated struct DaySummary: Equatable, Sendable {
    var due = 0
    var done = 0

    /// 0 to 1; a day with nothing due has no share.
    var share: Double? { due == 0 ? nil : Double(done) / Double(due) }
}
