import SwiftUI

/// The key under the runway: the dotted line is the daily plan, and what it is worth.
struct RunwayLegend: View {
    let dailyPlanCents: Int
    let currency: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            DottedLine()
                .stroke(Theme.planLine, style: Theme.Stroke.dotted)
                .frame(width: Theme.Spacing.xl, height: Theme.Spacing.hairline)
                .accessibilityHidden(true)
            Text("Daily plan \(Money.format(dailyPlanCents, currency: currency))")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .accessibilityElement(children: .combine)
    }
}
