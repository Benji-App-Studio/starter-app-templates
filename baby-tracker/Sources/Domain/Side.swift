import Foundation

/// Which breast a feeding or pumping timer runs on. `single` is the one timer of sleep and total pumping.
nonisolated enum Side: String, Codable, Sendable {
    case left, right, single

    /// The other breast, the one to start the next feed on.
    var other: Side { self == .left ? .right : .left }

    var title: String {
        switch self {
        case .left: "Left"
        case .right: "Right"
        case .single: "Timer"
        }
    }
}
