import SwiftUI

/// Numbers with their names, two in a row, on one card.
struct NumberGrid: View {
    let numbers: [(name: String, value: String)]

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)], spacing: Theme.Spacing.md) {
            ForEach(numbers, id: \.name) { number in
                VStack(alignment: .leading, spacing: 0) {
                    Text(number.value)
                        .font(Theme.Typeface.numeral)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(number.name)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(number.name)
                .accessibilityValue(number.value)
            }
        }
        .card()
    }
}
