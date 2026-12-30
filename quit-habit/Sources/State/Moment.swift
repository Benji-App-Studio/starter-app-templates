import Foundation

/// Everything won since the last celebration, shown as one page.
struct Moment: Identifiable, Equatable {
    let id = UUID()
    let trophies: [TrophyWin]
    let goals: [Goal]

    /// The goals to name: only the furthest one of each category, since the earlier ones are behind it.
    var topGoals: [Goal] {
        GoalCategory.allCases.compactMap { category in
            goals.filter { $0.category == category }.max { $0.index < $1.index }
        }
    }

    var points: Int { goals.count * ProgramConfig.pointsPerGoal }
}
