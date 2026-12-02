import Foundation

/// The streak plant is drawn in a 100 × 100 box (the RN app's SVG coordinates) and scaled.
nonisolated enum PlantMetrics {
    static let box: CGFloat = 100
    /// Where the stem ends for each stage, seed to garden.
    static let stemTop: [CGFloat] = [70, 58, 44, 34, 32]
    static let stemBase = CGPoint(x: 50, y: 70)
    static let stemWidth: CGFloat = 3
    static let branchWidth: CGFloat = 2.5
    static let seed = CGRect(x: 45.5, y: 63.8, width: 9, height: 6.4)
    static let bud = CGRect(x: 45, y: 33.5, width: 10, height: 13)
    static let soil = CGRect(x: 31, y: 67.5, width: 38, height: 6)
    static let rim = CGRect(x: 27, y: 67, width: 46, height: 8)
    static let rimRadius: CGFloat = 3
    /// The pot: a tapered body under the rim with softly rounded bottom corners.
    static let potTop: (left: CGPoint, right: CGPoint) = (CGPoint(x: 31, y: 74), CGPoint(x: 69, y: 74))
    static let potBottomY: CGFloat = 98
    static let potBottomInset: (outer: CGFloat, inner: CGFloat) = (36, 39)
    static let potCornerLift: CGFloat = 2
    static let flowerRadius: CGFloat = 6
    static let smallFlowerRadius: CGFloat = 4
    /// The plant grows up out of the pot, so it scales from the soil line.
    static let soilLine = 0.7
    /// A new stage starts this short and grows to full height.
    static let growFrom = 0.86
    /// With Reduce Motion a new stage fades in from this opacity instead.
    static let fadeFrom = 0.4
}
