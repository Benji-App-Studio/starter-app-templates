import SwiftUI

/// A small filled pill for typing an amount, like "$1,200.00" in the Budget screen.
struct AmountField: View {
    let label: String
    @Binding var text: String
    var currency: String

    var body: some View {
        HStack(spacing: 2) {
            Text(Money.symbol(currency))
                .foregroundStyle(Theme.secondary)
            TextField(label, text: $text, prompt: Text("0"))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .fixedSize()
                .frame(minWidth: 44, alignment: .trailing)
        }
        .font(Theme.Typeface.callout.monospacedDigit())
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(minHeight: 36)
        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.field - 2, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
    }
}
