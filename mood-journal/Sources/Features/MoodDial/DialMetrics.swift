import Foundation

/// The dial's drawing constants, in points and degrees.
nonisolated enum DialMetrics {
    /// The arc runs over the top, from upper left (198°) to upper right (342°), y pointing down.
    static let startAngle = 198.0
    static let endAngle = 342.0
    static let faceSize: CGFloat = 96
    static let trackWidth: CGFloat = 26
    /// The soft band under the coloured track.
    static let underlayWidth: CGFloat = 36
    /// The ring around the face, so it reads as something to pick up.
    static let halo: CGFloat = 6
    static let stepDot: CGFloat = 7
    /// Space above the face at the top of the arc, and below the ends.
    static let topInset: CGFloat = 8
    static let bottomInset: CGFloat = 24
    /// Largest radius as a share of the width.
    static let radiusShare: CGFloat = 0.42
    /// A disabled dial (a saved day, the paywall) sits a touch smaller.
    static let restingScale: CGFloat = 0.96
    static let defaultWidth: CGFloat = 350
}
