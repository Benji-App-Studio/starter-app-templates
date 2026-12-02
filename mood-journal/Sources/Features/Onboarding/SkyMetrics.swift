import Foundation

/// The check-in time drawing: a sun (or moon) on a dashed arc over a horizon.
nonisolated enum SkyMetrics {
    static let height: CGFloat = 132
    static let horizonInset: CGFloat = 18
    static let radiusShare: CGFloat = 0.36
    static let sun: CGFloat = 17
    static let star: CGFloat = 1.8
    static let dashes: [CGFloat] = [4, 7]
    static let arcWidth: CGFloat = 2
    static let horizonWidth: CGFloat = 1.5
    static let horizonOpacity = 0.6
    /// The moon is the sun with a bite of paper taken out up and to the right.
    static let biteShare: CGFloat = 0.82
    static let biteOffset = CGPoint(x: 9, y: -7)
    static let stars = [CGPoint(x: 46, y: -6), CGPoint(x: 34, y: 18), CGPoint(x: -44, y: 2)]
    /// Where the sun sits on the arc for each `checkInTime` answer, in degrees (y pointing down).
    static let angles: [String: Double] = ["morning": 200, "midday": 268, "evening": 334, "night": 300]
    static let defaultAngle = 268.0
}
