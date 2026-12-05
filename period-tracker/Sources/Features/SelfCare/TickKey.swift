import Foundation

/// Restarts the routine timer when the pose, pause or finish state changes.
struct TickKey: Hashable {
    let index: Int
    let isPaused: Bool
    let isFinished: Bool
}
