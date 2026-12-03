import SwiftUI

/// A treat icon and an amount, for prices on tiles and buttons.
struct PriceTag: View {
    let price: Price
    var tint: Color = Theme.ink

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Image(decorative: price.currency.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
            Text(price.amount, format: .number)
                .font(Theme.Typeface.label)
                .monospacedDigit()
                .foregroundStyle(tint)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(price.amount) \(price.currency.name.lowercased())")
    }
}
