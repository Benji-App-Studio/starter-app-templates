import SwiftUI

/// An amount in cents set in the serif with tabular figures. When the value changes it counts to
/// the new one instead of jumping.
struct MoneyText: View {
    let cents: Int
    let currency: String
    var font = Theme.Typeface.money
    var color = Theme.ink

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text(Money.format(cents, currency: currency))
            .font(font)
            .foregroundStyle(color)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(reduceMotion ? .opacity : .numericText(value: Double(cents)))
            .animation(Motion.count, value: cents)
    }
}
