import SwiftUI

/// What Berry is doing. Each mood is a pose that depends on the time, so Berry is never a still picture.
nonisolated enum BerryMood: Equatable, Sendable {
    case stand, wave, walk, eat, cheer, think, rest, sleep, point, hug

    /// The pose `t` seconds into the mood. With Reduce Motion the app asks for one fixed moment.
    func pose(at t: Double) -> BerryPose {
        var pose = BerryPose()
        let breath = sin(t * 2.1)
        pose.squash = breath * 0.012
        pose.leaves = sin(t * 2.1 - 0.7) * 1.6
        switch self {
        case .stand:
            pose.leftHand.x += breath * 4
            pose.rightHand.x -= breath * 4
        case .wave:
            let swing = sin(t * 7)
            pose.rightHand = CGPoint(x: 566 + swing * 20, y: 262 - abs(swing) * 6)
            pose.rightBend = 46
            pose.rightTurn = 180 + swing * 20
            pose.tilt = -2 + swing * 0.8
            pose.mouth = 0.55
        case .walk:
            let step = t * 9
            pose.leftStep = CGSize(width: sin(step) * 44, height: max(0, cos(step)) * 26)
            pose.rightStep = CGSize(width: -sin(step) * 44, height: max(0, -cos(step)) * 26)
            pose.lift = abs(sin(step)) * 10
            pose.tilt = 4 + sin(step) * 2.4
            pose.leftHand = CGPoint(x: 62 - sin(step) * 30, y: 556)
            pose.rightHand = CGPoint(x: 566 + sin(step) * 30, y: 556)
            pose.leaves = -sin(step * 2) * 5
        case .eat:
            let chew = (sin(t * 15) + 1) / 2
            pose.mouth = chew
            pose.squash = (chew - 0.5) * 0.05
            pose.leftHand = CGPoint(x: 176, y: 470)
            pose.leftBend = -70
            pose.leftTurn = -140
            pose.rightHand = CGPoint(x: 386, y: 470)
            pose.rightBend = -70
            pose.rightTurn = 140
            pose.eyes = 0
        case .cheer:
            let jump = abs(sin(t * 5.2))
            let wiggle = sin(t * 10.4)
            pose.lift = jump * 64
            pose.squash = jump < 0.2 ? 0.07 * (1 - jump * 5) : -0.02
            pose.leftHand = CGPoint(x: 34 + wiggle * 12, y: 236)
            pose.leftBend = 40
            pose.leftTurn = 190
            pose.rightHand = CGPoint(x: 596 + wiggle * 12, y: 236)
            pose.rightBend = 40
            pose.rightTurn = 170
            pose.leftStep = CGSize(width: -14 * jump, height: 64 * jump)
            pose.rightStep = CGSize(width: 14 * jump, height: 64 * jump)
            pose.mouth = 1
            pose.eyes = 0
            pose.leaves = -wiggle * 4
        case .think:
            pose.leftHand = CGPoint(x: 214, y: 448 + breath * 5)
            pose.leftBend = -78
            pose.leftTurn = -158
            pose.look = CGSize(width: 10 + sin(t * 0.9) * 7, height: -12)
            pose.tilt = 3 + sin(t * 0.9) * 2
            pose.mouth = -0.2
        case .rest:
            pose.tilt = -14 + breath * 0.8
            pose.squash = 0.05 + breath * 0.02
            pose.leftHand = CGPoint(x: 168, y: 486)
            pose.leftBend = -60
            pose.leftTurn = -120
            pose.rightHand = CGPoint(x: 398, y: 486)
            pose.rightBend = -60
            pose.rightTurn = 120
            pose.eyes = 0
        case .sleep:
            let slow = sin(t * 1.3)
            pose.squash = 0.03 + slow * 0.025
            pose.tilt = 5 + slow
            pose.eyes = -1
            pose.leaves = 5 + slow * 2
        case .point:
            pose.leftHand = CGPoint(x: -24 + breath * 8, y: 372)
            pose.leftBend = 10
            pose.leftTurn = 92
            pose.look = CGSize(width: -14, height: 2)
            pose.mouth = 0.4
        case .hug:
            pose.leftHand = CGPoint(x: 236, y: 486)
            pose.leftBend = -70
            pose.leftTurn = -110
            pose.rightHand = CGPoint(x: 330, y: 486)
            pose.rightBend = -70
            pose.rightTurn = 110
            pose.eyes = 0
            pose.tilt = sin(t * 1.8) * 3
        }
        if pose.eyes == 1 { pose.eyes = Self.blink(at: t) }
        return pose
    }

    /// The moment shown with Reduce Motion: eyes open, the arm up, no step half done.
    var still: Double {
        switch self {
        case .wave: 0.22
        case .cheer: 0.3
        case .eat: 0
        default: 1.2
        }
    }

    /// Open, with a quick blink every few seconds and now and then two.
    private static func blink(at t: Double) -> Double {
        let cycle = t.truncatingRemainder(dividingBy: 7.3)
        for start in [2.4, 5.6, 5.9] where cycle > start && cycle < start + 0.16 {
            return abs((cycle - start) / 0.08 - 1)
        }
        return 1
    }
}
