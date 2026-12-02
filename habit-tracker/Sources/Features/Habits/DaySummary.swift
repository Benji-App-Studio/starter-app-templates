import Foundation

/// How many habits were due on a day and how many of them were done.
nonisolated struct DaySummary: Equatable, Sendable {
    var scheduled = 0
    var done = 0
}
