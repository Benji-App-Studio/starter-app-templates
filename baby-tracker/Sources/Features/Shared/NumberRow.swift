import SwiftUI

/// A decimal field with a unit, for weight, height, head size and temperature.
struct NumberRow: View {
    let label: String
    let unit: String
    @Binding var value: Double?

    var body: some View {
        FormRow(label: label) {
            TextField("Add", value: $value, format: .number.precision(.fractionLength(0...2)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(Theme.Typeface.body.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: 120)
            Text(unit)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        }
    }
}
