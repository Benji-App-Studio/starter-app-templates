import SwiftUI

/// One of the four large figures under a report.
struct BigNumber: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.numeralSmall)
                .monospacedDigit()
                .foregroundStyle(Theme.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                // Numbers roll when the week changes; a weekday name or a dash only fades.
                .contentTransition(value.contains(where: \.isNumber) ? .numericText() : .opacity)
            Text(label)
                .font(Theme.Typeface.micro)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
