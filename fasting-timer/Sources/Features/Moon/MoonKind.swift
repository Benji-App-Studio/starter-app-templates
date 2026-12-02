import Foundation

/// What one night's moon shows. A night short of its goal is a phase; only a reached goal is full.
enum MoonKind: Equatable {
    /// No fast on that night: a dark disc.
    case none
    /// A finished fast short of its goal, as a share of that goal.
    case partial(Double)
    /// The fast running now, as a share of its goal.
    case running(Double)
    /// A fast reached its goal.
    case reached

    /// The lit share drawn. Short nights stop below full, so a full moon always means the goal.
    var lit: Double {
        switch self {
        case .none: 0
        case .partial(let share), .running(let share): min(max(share, 0), Theme.Moon.partialCap)
        case .reached: 1
        }
    }
}
