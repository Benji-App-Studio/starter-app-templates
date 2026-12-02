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
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            MoneyText(cents: spentCents, currency: currency, font: Theme.Typeface.display, color: isOver ? Theme.over : Theme.ink)
            Text("of \(Money.format(budgetCents, currency: currency))")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        // The ring has a fixed size, so its centre stops growing at the largest standard size; the
        // rows under the ring carry the same numbers at any size.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .combine)
    }
}
