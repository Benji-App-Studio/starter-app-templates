import Foundation

/// Goal arithmetic shared by the dashboard, the category pages and the celebration queue.
nonisolated enum GoalBook {
    static func reached(in snapshot: ProgressSnapshot) -> [Goal] {
        GoalCategory.allCases.flatMap { category in
            category.goals.filter { $0.isReached(in: snapshot) }
        }
    }

    /// The closest goal not yet reached, across every category, by how far along it is.
    static func next(in snapshot: ProgressSnapshot) -> Goal? {
        GoalCategory.allCases
            .compactMap { category in category.goals.first { !$0.isReached(in: snapshot) } }
            .max { $0.progress(in: snapshot) < $1.progress(in: snapshot) }
    }

    static func points(in snapshot: ProgressSnapshot) -> Int {
        reached(in: snapshot).count * ProgramConfig.pointsPerGoal
    }

    static func level(in snapshot: ProgressSnapshot) -> Int {
        points(in: snapshot) / ProgramConfig.pointsPerLevel + 1
    }
}
