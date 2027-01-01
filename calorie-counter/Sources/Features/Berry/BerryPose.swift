import SwiftUI

/// Where every movable part of Berry is, on a 630 × 720 sheet. Poses are plain numbers, so Berry can
/// move from any pose to any other one.
nonisolated struct BerryPose: Equatable, Sendable {
    /// Moves the whole body; the feet stay unless `legs` moves them.
    var lift = 0.0
    /// Shorter and wider above 0, taller and thinner below 0.
    var squash = 0.0
    /// Degrees, around the feet.
    var tilt = 0.0
    var leftHand = CGPoint(x: 52, y: 572)
    var leftBend = -34.0
    var rightHand = CGPoint(x: 578, y: 572)
    var rightBend = -34.0
    /// Degrees. 0 points the fingers down.
    var leftTurn = 0.0
    var rightTurn = 0.0
    /// How far each foot is off the ground and in front of the body.
    var leftStep = CGSize.zero
    var rightStep = CGSize.zero
    /// 0 closed smile, 1 wide open.
    var mouth = 0.0
    /// 1 open, 0 closed (a happy arc), -1 closed downwards (asleep).
    var eyes = 1.0
    /// Moves the face inside the body: Berry looks somewhere.
    var look = CGSize.zero
    /// Degrees the leaves and the stem lag behind the body.
    var leaves = 0.0

    func mixed(with other: BerryPose, by amount: Double) -> BerryPose {
        func mix(_ a: Double, _ b: Double) -> Double { a + (b - a) * amount }
        func mix(_ a: CGPoint, _ b: CGPoint) -> CGPoint { CGPoint(x: mix(a.x, b.x), y: mix(a.y, b.y)) }
        func mix(_ a: CGSize, _ b: CGSize) -> CGSize { CGSize(width: mix(a.width, b.width), height: mix(a.height, b.height)) }
        return BerryPose(
            lift: mix(lift, other.lift), squash: mix(squash, other.squash), tilt: mix(tilt, other.tilt),
            leftHand: mix(leftHand, other.leftHand), leftBend: mix(leftBend, other.leftBend),
            rightHand: mix(rightHand, other.rightHand), rightBend: mix(rightBend, other.rightBend),
            leftTurn: mix(leftTurn, other.leftTurn), rightTurn: mix(rightTurn, other.rightTurn),
            leftStep: mix(leftStep, other.leftStep), rightStep: mix(rightStep, other.rightStep),
            mouth: mix(mouth, other.mouth), eyes: mix(eyes, other.eyes),
            look: mix(look, other.look), leaves: mix(leaves, other.leaves)
        )
    }
}
