import SwiftUI

/// The amount being typed, large and centred above the keypad.
struct TypedAmount: View {
    let amount: AmountInput
    let currency: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text(amount.display(currency: currency))
            .font(Theme.Typeface.numeralSheet)
            .foregroundStyle(amount.isEmpty ? Theme.muted : Theme.ink)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(reduceMotion ? .opacity : .numericText(value: Double(amount.cents)))
            .animation(Motion.quick, value: amount)
            .frame(maxWidth: .infinity)
            .accessibilityLabel("Amount")
            .accessibilityValue(amount.display(currency: currency))
    }
}
