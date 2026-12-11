import Foundation

/// The choices on "Commit to learning!".
struct StreakGoal: Identifiable, Hashable, Sendable {
    let days: Int
    let label: String

    var id: Int { days }

    static let all = [
        StreakGoal(days: 7, label: "Good"),
        StreakGoal(days: 14, label: "Great"),
        StreakGoal(days: 30, label: "Incredible"),
        StreakGoal(days: 50, label: "Unstoppable"),
    ]
}
