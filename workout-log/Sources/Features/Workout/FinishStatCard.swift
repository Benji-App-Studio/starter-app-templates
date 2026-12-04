import SwiftUI

/// One of the three cards on the finish summary: a coloured face with its label and the number on a
/// plain inner panel.
struct FinishStatCard: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onAccent)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.label)
                .padding(.vertical, Theme.Spacing.xs)
            Text(value)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
                .contentTransition(.numericText())
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.finishStatValue)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.table))
                .padding([.horizontal, .bottom], Theme.Spacing.xxs)
        }
        .background(tint, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
