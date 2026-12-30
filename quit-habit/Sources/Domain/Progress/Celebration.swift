import Foundation

/// Something to celebrate: a trophy won or a goal reached.
nonisolated enum Celebration: Hashable, Sendable {
    case trophy(TrophyWin)
    case goal(Goal)
}
