import Foundation

/// The year grid's drawing constants.
nonisolated enum PixelMetrics {
    static let gap: CGFloat = 3
    /// Room for the day numbers on the left.
    static let rowLabels: CGFloat = 22
    /// Room for the month letters on top.
    static let header: CGFloat = 18
    static let cornerShare: CGFloat = 0.28
    static let todayStroke: CGFloat = 1.5
    /// Room kept free on the right so today's ring and the outlines of December's days are not cut off.
    static let trailingInset: CGFloat = 3
    static let labelSize: CGFloat = 11
    static let monthLetters = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]
    static let dayLabels = [1, 8, 15, 22, 29]
    static let defaultWidth: CGFloat = 350
    static let legendSwatch: CGFloat = 12
}
