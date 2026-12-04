import SwiftUI

/// A labelled number field on the meal form: the name, the typed value and its unit. A field
/// outside its range is outlined in record red with what it accepts under it.
struct MealNumberField: View {
    let title: String
    let unit: String
    @Binding var value: Double?
    let range: ClosedRange<Double>
    var tint: Color = Theme.ink

    private var isInvalid: Bool { value.map { !range.contains($0) } ?? false }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.column)
                .foregroundStyle(tint)
            HStack(spacing: Theme.Spacing.xs) {
                TextField("0", value: $value, format: .number.precision(.fractionLength(0...1)))
                    .keyboardType(.decimalPad)
                    .font(Theme.Typeface.stepper)
                    .foregroundStyle(Theme.ink)
                Text(unit)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.fieldHeight)
            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.table)
                    .strokeBorder(isInvalid ? Theme.record : .clear, lineWidth: Theme.Size.selectBorder)
            }
            if isInvalid {
                Text("Between \(Int(range.lowerBound)) and \(Int(range.upperBound))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.record)
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: isInvalid)
        .accessibilityElement(children: .combine)
    }
}
