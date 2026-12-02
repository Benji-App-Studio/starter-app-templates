import Foundation

/// Where each day of a year sits: twelve month columns, up to 31 day rows.
struct PixelGrid {
    let width: CGFloat
    let cell: CGFloat
    let height: CGFloat

    init(width: CGFloat) {
        self.width = width
        cell = max(1, (width - PixelMetrics.rowLabels - PixelMetrics.trailingInset - PixelMetrics.gap * 11) / 12)
        height = PixelMetrics.header + 31 * (cell + PixelMetrics.gap)
    }

    /// `month` and `day` are 1-based.
    func rect(month: Int, day: Int) -> CGRect {
        CGRect(
            x: PixelMetrics.rowLabels + CGFloat(month - 1) * (cell + PixelMetrics.gap),
            y: PixelMetrics.header + CGFloat(day - 1) * (cell + PixelMetrics.gap),
            width: cell,
            height: cell
        )
    }

    /// The day under a touch, or nil outside the squares.
    func day(at point: CGPoint, year: Int) -> String? {
        let month = Int(((point.x - PixelMetrics.rowLabels) / (cell + PixelMetrics.gap)).rounded(.down)) + 1
        let day = Int(((point.y - PixelMetrics.header) / (cell + PixelMetrics.gap)).rounded(.down)) + 1
        guard (1...12).contains(month), day >= 1, day <= DayKey.daysInMonth(year: year, month: month) else { return nil }
        return DayKey.key(year: year, month: month, day: day)
    }
}
