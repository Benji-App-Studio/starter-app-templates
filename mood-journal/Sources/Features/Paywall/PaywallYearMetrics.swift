import Foundation

/// The paywall's year: twelve month rows of up to 31 days, a short band rather than a tall grid,
/// so the plans still sit above the button on the smallest phone.
nonisolated enum PaywallYearMetrics {
    static let gap: CGFloat = 2
    static let rowLabels: CGFloat = 16
    static let cornerShare: CGFloat = 0.3
    static let labelSize: CGFloat = 9
    /// How many days the filling edge spreads over, so the colour arrives softly.
    static let edge = 10.0
    static let monthLetters = PixelMetrics.monthLetters
    /// A plausible year, mostly okay to good with a few hard days, as scores 1–5.
    static let pattern = [4, 3, 4, 5, 3, 4, 2, 4, 4, 3, 5, 4, 3, 1, 4, 4, 5, 3, 4, 2, 3, 4, 5, 4, 3]
}
