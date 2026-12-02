import CoreGraphics

/// The vertical bands of the week chart: value labels on top, the bars, weekday labels below.
enum WeekChartMetrics {
    static let valueHeight = Theme.Size.chartLabel
    static let labelHeight = Theme.Size.chartLabel
    static var plotHeight: CGFloat { Theme.Size.weekChart - valueHeight - labelHeight - Theme.Spacing.xs * 2 }
    static let barWidth = Theme.Size.weekBar
    static let emptyBar = Theme.Size.emptyBar
}
