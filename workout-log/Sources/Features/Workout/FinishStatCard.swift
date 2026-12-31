import SwiftUI

/// One of the three tiles after Finish: a coloured frame whose header carries a small icon and the
/// label, around a dark panel with the number and its unit on one line ("12 min", "1,240 kg").
struct FinishStatCard: View {
    let title: String
    let symbol: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(spacing: 0) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.label)
                .labelStyle(.titleAndIcon)
                .foregroundStyle(Theme.onAccent)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.label)
                .padding(.horizontal, Theme.Spacing.xxs)
                .padding(.vertical, Theme.Spacing.xxs + Theme.Spacing.hair)
            Text(value)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.onHero)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
                .contentTransition(.numericText())
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.finishStatValue)
                .background(Theme.heroBottom, in: .rect(cornerRadius: Theme.Radius.table - Theme.Spacing.xxs))
                .padding([.horizontal, .bottom], Theme.Spacing.xxs)
        }
        .background(tint, in: .rect(cornerRadius: Theme.Radius.table))
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .combine)
    }
}
