import Foundation

/// The mood line's drawing constants.
nonisolated enum TrendMetrics {
    static let height: CGFloat = 220
    static let top: CGFloat = 14
    static let bottom: CGFloat = 26
    static let side: CGFloat = 8
    /// Room for "Great", "Okay", "Awful" on the left.
    static let labelGutter: CGFloat = 44
    /// A date label closer than this to today's (end-aligned) label is skipped so they never collide.
    static let lastLabelClearance: CGFloat = 64
    static let lineWidth: CGFloat = 2
    static let lineOpacity = 0.55
    static let labelGap: CGFloat = 10
    static let baseline: CGFloat = 4
    static let todayRing: CGFloat = 2
    static let dotRing: CGFloat = 1.5
    /// Dot radius for a week, a month, a quarter, and on a dense line.
    static let dotWeek: CGFloat = 6
    static let dotMonth: CGFloat = 4
    static let dotQuarter: CGFloat = 5
    static let dotDense: CGFloat = 3
    static let todayGrowth: CGFloat = 2
    static let labelSize: CGFloat = 11
    static let dashes: [CGFloat] = [3, 5]
    /// How far the mood bands reach past the top and bottom rules, and their corner.
    static let bandOverhang: CGFloat = 8
    static let bandRadius: CGFloat = 8
    /// A change in mean score smaller than this reads as steady in the VoiceOver summary.
    static let steadyBand = 0.3
}
