import Foundation

/// A full-screen moment queued at the root: a trophy won or a goal reached.
nonisolated enum Celebration: Identifiable, Hashable, Sendable {
    case trophy(Trophy, Date)
    case goal(Goal)

    var id: String {
        switch self {
        case .trophy(let trophy, _): "trophy-\(trophy.rawValue)"
        case .goal(let goal): "goal-\(goal.id)"
        }
    }
}
