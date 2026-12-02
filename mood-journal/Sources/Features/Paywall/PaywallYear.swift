import SwiftUI

/// A year in pixels that fills with colour once, day by day, as the paywall's one entrance.
/// `@Animatable`, so `revealed` going from 0 to 1 redraws the grid on every frame.
@Animatable
struct PaywallYear: View {
    var revealed: Double

    var body: some View {
        Canvas { context, size in
            let gap = PaywallYearMetrics.gap
            let cell = (size.width - PaywallYearMetrics.rowLabels - gap * 30) / 31
            let year = Calendar.current.component(.year, from: .now)
            let label = Font.system(size: PaywallYearMetrics.labelSize, weight: .medium)
            var dayOfYear = 0
            for month in 1...12 {
                let y = CGFloat(month - 1) * (cell + gap)
                context.draw(
                    Text(PaywallYearMetrics.monthLetters[month - 1]).font(label).foregroundStyle(Theme.muted),
                    at: CGPoint(x: PaywallYearMetrics.rowLabels / 2 - 2, y: y + cell / 2)
                )
                for day in 1...DayKey.daysInMonth(year: year, month: month) {
                    let rect = CGRect(x: PaywallYearMetrics.rowLabels + CGFloat(day - 1) * (cell + gap), y: y, width: cell, height: cell)
                    let square = Path(roundedRect: rect, cornerRadius: cell * PaywallYearMetrics.cornerShare)
                    context.fill(square, with: .color(Theme.emptyDay))
                    let front = revealed * 365 - Double(dayOfYear)
                    let opacity = min(1, max(0, front / PaywallYearMetrics.edge))
                    if opacity > 0 {
                        let pattern = PaywallYearMetrics.pattern
                        let score = pattern[(dayOfYear * 7 + dayOfYear / 9) % pattern.count]
                        context.fill(square, with: .color(Theme.mood(Mood(score: score)).opacity(opacity)))
                    }
                    dayOfYear += 1
                }
            }
        }
        .aspectRatio(PaywallYear.aspect, contentMode: .fit)
        .accessibilityHidden(true)
    }

    /// Width to height for 31 day columns and 12 month rows with their gaps and labels.
    static let aspect: CGFloat = 2.74
}
