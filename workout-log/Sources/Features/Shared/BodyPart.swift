import CoreGraphics

/// One drawn piece of the body figure in a 100 × 200 unit box. `muscle` nil is skin (head, hands).
struct BodyPart: Sendable {
    let muscle: MuscleGroup?
    let rect: CGRect
    let corner: CGFloat

    init(_ muscle: MuscleGroup?, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, corner: CGFloat = 6) {
        self.muscle = muscle
        rect = CGRect(x: x, y: y, width: width, height: height)
        self.corner = corner
    }
}
