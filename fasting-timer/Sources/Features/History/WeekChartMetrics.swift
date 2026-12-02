import CoreGraphics

/// The vertical bands of the week chart: value labels on top, the bars, weekday labels below.
enum WeekChartMetrics {
    static let valueHeight: CGFloat = 20
    static let labelHeight: CGFloat = 20
    static var plotHeight: CGFloat { Theme.Size.weekChart - valueHeight - labelHeight - Theme.Spacing.xs * 2 }
    static let barWidth: CGFloat = 20
    static let emptyBar: CGFloat = 4
}
