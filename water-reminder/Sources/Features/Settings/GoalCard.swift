import SwiftUI

/// The goal card in Settings: the daily goal big and white on the accent, what it is, and how to
/// change it, with Pip drifting faintly behind.
struct GoalCard: View {
    let amount: String
    let isCustom: Bool

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(amount)
                    .font(Theme.Typeface.numeralHero)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.hero)
                Text(isCustom ? "Your custom goal" : "Recommended goal")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(.white)
                Text("Change weight, activity or weather")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.75))
            }
            Spacer(minLength: 0)
            if !typeSize.isAccessibilitySize { Chevron(color: .white.opacity(0.75)) }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.settingsCard, alignment: .leading)
        .background(alignment: .topTrailing) {
            Image(decorative: "pip-fly")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.settingsArt)
                .opacity(0.22)
                .offset(x: Theme.Spacing.sm, y: Theme.Spacing.md)
                .accessibilityHidden(true)
        }
        .background(Theme.accent)
        .clipShape(.rect(cornerRadius: Theme.Radius.settingsCard))
        .contentShape(.rect(cornerRadius: Theme.Radius.settingsCard))
        .accessibilityElement(children: .combine)
    }
}
