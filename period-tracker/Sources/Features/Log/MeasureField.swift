import SwiftUI

/// A number field with a unit, empty when nothing is logged.
struct MeasureField: View {
    let title: String
    let unit: String
    @Binding var value: Double?
    var focused: FocusState<Bool>.Binding

    var body: some View {
        HStack {
            Text(title)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Spacer()
            TextField("–", value: $value, format: .number.precision(.fractionLength(0...1)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(Theme.Typeface.body.weight(.semibold))
                .frame(maxWidth: 100)
                .focused(focused)
            Text(unit)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
        }
        .frame(minHeight: Theme.Size.tapTarget)
    }
}
