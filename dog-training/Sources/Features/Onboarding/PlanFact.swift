import SwiftUI

/// A round badge with a number and a word, on the "almost ready" page.
struct PlanFact: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.stat.monospacedDigit())
                .foregroundStyle(Theme.onCaramel)
            Text(label)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.onCaramel)
                .multilineTextAlignment(.center)
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.smallArt)
        .background(Theme.caramel, in: .rect(cornerRadius: Theme.Radius.card))
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
    }
}
