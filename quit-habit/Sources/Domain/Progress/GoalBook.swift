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

    /// Points are kept once earned: a restarted counter un-reaches time goals but never takes points back.
    static func points(in snapshot: ProgressSnapshot, earned: Set<String>) -> Int {
        earned.union(reached(in: snapshot).map(\.id)).count * ProgramConfig.pointsPerGoal
    }

    static func level(in snapshot: ProgressSnapshot, earned: Set<String>) -> Int {
        points(in: snapshot, earned: earned) / ProgramConfig.pointsPerLevel + 1
    }
}
