import SwiftUI

/// How a way to earn leaves looks: the reward, what to do and the button, or "Earned" once taken.
struct EarnRowLabel: View {
    let reward: Int
    let title: String
    let button: String
    let isClaimed: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            LeafLabel(count: reward, font: Theme.Typeface.headline)
                .frame(minWidth: Theme.Size.swatch, alignment: .leading)
            Text(title)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
            Spacer(minLength: Theme.Spacing.xs)
            if isClaimed {
                Label("Earned", systemImage: "checkmark.circle.fill")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.forest)
            } else {
                Text(button)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget - Theme.Spacing.xs)
                    .background(Theme.accent, in: .capsule)
            }
        }
        .padding(Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.primaryButton)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        .animation(Motion.quick, value: isClaimed)
    }
}
