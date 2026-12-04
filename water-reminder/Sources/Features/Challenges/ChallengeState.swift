import Foundation

/// Where the running challenge stands today.
enum ChallengeState: Equatable {
    /// `day` is 1-based; `todayDone` is true once today's goal is met with the rule kept.
    case running(day: Int, todayDone: Bool)
    /// A past day missed the goal or broke the rule.
    case missed(day: String)
    /// All ten days done.
    case finished
}
