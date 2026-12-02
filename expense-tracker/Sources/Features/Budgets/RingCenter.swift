import SwiftUI

/// The month's spend in the middle of the ring.
struct RingCenter: View {
    let spentCents: Int
    let budgetCents: Int
    let isOver: Bool
    let currency: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text("Spent so far")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            MoneyText(cents: spentCents, currency: currency, font: Theme.Typeface.display, color: isOver ? Theme.over : Theme.ink)
            Text("of \(Money.format(budgetCents, currency: currency))")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .combine)
    }
}
