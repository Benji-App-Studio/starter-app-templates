import Foundation

/// Radii and strokes for the four rings at a given diameter. Strokes follow the size so a small ring
/// keeps room for its number.
struct RingGeometry {
    let outerStroke: CGFloat
    let innerStroke: CGFloat
    let outerDiameter: CGFloat
    let proteinDiameter: CGFloat
    let carbsDiameter: CGFloat
    let fatDiameter: CGFloat
    /// Width of the empty middle inside the fat ring.
    let hole: CGFloat

    init(size: CGFloat) {
        outerStroke = min(max(size * 0.06, 8), 18)
        innerStroke = min(max(size * 0.022, 3.5), 6)
        let gap = min(max(size * 0.018, 3), 5)
        let outerRadius = (size - outerStroke) / 2
        let proteinRadius = outerRadius - outerStroke / 2 - gap - innerStroke / 2
        let carbsRadius = proteinRadius - innerStroke - gap
        let fatRadius = carbsRadius - innerStroke - gap
        outerDiameter = outerRadius * 2
        proteinDiameter = proteinRadius * 2
        carbsDiameter = carbsRadius * 2
        fatDiameter = fatRadius * 2
        hole = (fatRadius - innerStroke / 2) * 2
    }

    /// Point size for the number in the middle, set compressed. A four-digit number with its comma
    /// ("2,450") takes about three quarters of the hole, so it never touches the inner ring.
    var numeralSize: CGFloat { (hole * 0.36).rounded() }

    /// Width given to the text in the middle. The lines under the number sit where the circle is
    /// already narrowing, so this leaves a clear margin to the inner ring even on the small rings.
    var centerWidth: CGFloat { hole * 0.78 }
}
