import Foundation

/// One timed part of a class: getting into a pose, turning to the other side, or holding.
struct ClassPart: Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        /// Noa names the pose and says how to do it while you get into it.
        case move
        /// From the first side to the second.
        case turn
        case hold
    }

    let kind: Kind
    let pose: Pose
    let seconds: Int
    /// 1 or 2 for poses done on both sides, nil otherwise.
    let side: Int?
    /// Which pose of the class this is, counting from 0.
    let poseIndex: Int
}

/// A class as the player runs it. The player, the length on every card and the calorie estimate all
/// use this one list, so they always agree.
enum ClassTimeline {
    /// Time to settle, hear the first pose and get into it.
    static let firstMove = 16
    static let move = 12
    static let turn = 5

    /// `hold` turns the seconds of a step into the seconds at your level. A pose with two sides is
    /// held half as long on each, rounded up to five seconds.
    static func parts(of item: StretchClass, hold: (Int) -> Int) -> [ClassPart] {
        let poses = item.steps.compactMap { step in Catalog.pose(step.poseID).map { ($0, step.seconds) } }
        return poses.enumerated().flatMap { index, entry in
            let (pose, written) = entry
            let total = hold(written)
            let lead = ClassPart(kind: .move, pose: pose, seconds: index == 0 ? firstMove : move,
                                 side: pose.sided ? 1 : nil, poseIndex: index)
            guard pose.sided else {
                return [lead, ClassPart(kind: .hold, pose: pose, seconds: total, side: nil, poseIndex: index)]
            }
            let half = Int((Double(total) / 2 / 5).rounded(.up)) * 5
            return [
                lead,
                ClassPart(kind: .hold, pose: pose, seconds: half, side: 1, poseIndex: index),
                ClassPart(kind: .turn, pose: pose, seconds: turn, side: 2, poseIndex: index),
                ClassPart(kind: .hold, pose: pose, seconds: half, side: 2, poseIndex: index),
            ]
        }
    }
}
