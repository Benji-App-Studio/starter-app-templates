import Foundation

/// Where today sits, for the Today hero.
enum CycleStatus: Equatable, Sendable {
    /// No period logged yet.
    case noData
    /// Day `day` of a logged period.
    case period(day: Int)
    /// The next period is `days` away.
    case upcoming(days: Int)
    case dueToday
    /// The expected start passed `days` ago with no period logged.
    case late(days: Int)
}
