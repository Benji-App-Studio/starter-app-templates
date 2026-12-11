import Foundation

/// One timed stretch of the player: the get-ready lead-in, or a pose held on one side.
struct PlayerSegment: Hashable {
    enum Kind: Hashable { case ready, hold }

    let kind: Kind
    let pose: Pose
    let seconds: Int
    /// 1 or 2 for sided poses, nil otherwise.
    let side: Int?
    /// Which pose of the class this is, counting from 0.
    let poseIndex: Int

    /// Splits sided poses into two halves and puts a short lead-in first.
    static func sequence(for item: StretchClass, hold: (Int) -> Int, readySeconds: Int) -> [PlayerSegment] {
        var segments: [PlayerSegment] = []
        let poses = item.steps.compactMap { step in Catalog.pose(step.poseID).map { ($0, step.seconds) } }
        if let first = poses.first?.0 {
            segments.append(PlayerSegment(kind: .ready, pose: first, seconds: readySeconds, side: nil, poseIndex: 0))
        }
        for (index, entry) in poses.enumerated() {
            let total = hold(entry.1)
            if entry.0.sided {
                let half = max(5, Int((Double(total) / 2 / 5).rounded()) * 5)
                segments.append(PlayerSegment(kind: .hold, pose: entry.0, seconds: half, side: 1, poseIndex: index))
                segments.append(PlayerSegment(kind: .hold, pose: entry.0, seconds: half, side: 2, poseIndex: index))
            } else {
                segments.append(PlayerSegment(kind: .hold, pose: entry.0, seconds: total, side: nil, poseIndex: index))
            }
        }
        return segments
    }
}
