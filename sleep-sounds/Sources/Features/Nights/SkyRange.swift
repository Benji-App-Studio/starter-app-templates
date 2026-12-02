import Foundation

/// The stretch of the night the chart shows, top to bottom, and where an hour falls on it. Always
/// at least 10 pm to 1 am so a short week still reads as a night; it grows to fit what played,
/// from 6 pm to 6 am at most.
struct SkyRange {
    let lower: Double
    let upper: Double
    /// Height of the plot in points.
    let height: CGFloat

    private static let earliest = 18.0
    private static let latest = 30.0
    private static let usualLower = 22.0
    private static let usualUpper = 25.0
    private static let minimumSpan = 3.0
    /// The first and last lines sit this far inside the plot, so their labels are not cut off.
    private static let inset = Theme.Spacing.xs

    init(windows: [NightWindow], height: CGFloat) {
        let lowest = min(windows.map(\.start).min() ?? Self.usualLower, Self.usualLower).rounded(.down)
        let highest = max(windows.map(\.end).max() ?? Self.usualUpper, Self.usualUpper).rounded(.up)
        lower = max(Self.earliest, lowest)
        upper = min(Self.latest, max(highest, lower + Self.minimumSpan))
        self.height = height
    }

    /// Whole hours to draw a line at: every hour on a short night, every second on a long one.
    var ticks: [Double] {
        let step = upper - lower <= 5 ? 1.0 : 2.0
        let first = (lower / step).rounded(.up) * step
        return Array(stride(from: first, through: upper, by: step))
    }

    /// The vertical position of `hour`, clamped to the plot.
    func y(_ hour: Double) -> CGFloat {
        let fraction = (min(upper, max(lower, hour)) - lower) / (upper - lower)
        return Self.inset + fraction * (height - 2 * Self.inset)
    }

    /// The drawn length of a stretch of listening, never shorter than `minimum`.
    func length(of window: NightWindow, minimum: CGFloat) -> CGFloat {
        max(minimum, y(window.end) - y(window.start))
    }
}
