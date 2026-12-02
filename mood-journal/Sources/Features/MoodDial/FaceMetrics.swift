import Foundation

/// The face is drawn in a 100 × 100 box and scaled to its size.
nonisolated enum FaceMetrics {
    static let box: CGFloat = 100
    static let radius: CGFloat = 46
    static let eyeY: CGFloat = 42
    static let leftEyeX: CGFloat = 35
    static let rightEyeX: CGFloat = 65
    static let eyeWidth: CGFloat = 4.6
    /// Eye height at awful, at 60 % and at great: they squint on the happiest faces.
    static let eyeHeights: (low: CGFloat, mid: CGFloat, high: CGFloat) = (4.2, 5, 2.6)
    static let mouthLeft: CGFloat = 33
    static let mouthRight: CGFloat = 67
    /// The mouth's control point: -22 frowns, +22 smiles.
    static let mouthCurve: CGFloat = 22
    /// Where the mouth sits: lower when sad, a little higher when happy.
    static let mouthYLow: CGFloat = 68
    static let mouthYHigh: CGFloat = 62
    static let mouthStroke: CGFloat = 5.5
}
