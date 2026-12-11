import Foundation

/// The screens shown after a session is saved, in order.
enum WrapUpStep: Hashable {
    case summary
    case share
    case achievement(Achievement)
    case levelUp
    case dailyGoal
    case streak
    case streakGoal
}
