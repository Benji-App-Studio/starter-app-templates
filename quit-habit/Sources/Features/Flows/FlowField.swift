import SwiftUI

/// The one text field of a flow page. Its keyboard opens once the page has arrived.
struct FlowField: View {
    let prompt: String
    @Binding var text: String
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(prompt, text: $text, axis: .vertical)
            .lineLimit(1...4)
            .font(Theme.Typeface.body)
            .focused($isFocused)
            .card()
            .focusAfterArrival($isFocused)
    }
}

/// The same for an amount of money.
struct FlowAmountField: View {
    let title: String
    @Binding var amount: Double?
    let currencyCode: String
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text(Currency.symbol(for: currencyCode))
                .foregroundStyle(Theme.secondary)
                .accessibilityHidden(true)
            TextField("0", value: $amount, format: .number.precision(.fractionLength(0...2)))
                .keyboardType(.decimalPad)
                .foregroundStyle(Theme.ink)
                .focused($isFocused)
                .accessibilityLabel(title)
        }
        .font(Theme.Typeface.figure)
        .card()
        .focusAfterArrival($isFocused)
    }
}
