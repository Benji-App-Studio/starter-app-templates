import SwiftUI

/// One quest: its glyph, title, progress bar, reward, and a Claim button once it's done.
struct QuestCard: View {
    let quest: Quest
    let isClaimed: Bool
    let onClaim: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: quest.symbol)
                .font(Theme.Icon.cell)
                .foregroundStyle(quest.isComplete ? Theme.success : Theme.select)
                .frame(width: Theme.Size.iconCell, height: Theme.Size.iconCell)
                .background(quest.isComplete ? Theme.successTint : Theme.selectTint, in: .rect(cornerRadius: Theme.Radius.table))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(quest.title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                FillBar(value: quest.fraction, tint: quest.isComplete ? Theme.success : Theme.select)
                Text("\(min(quest.progress, quest.target).formatted()) / \(quest.target.formatted()) · \(quest.coins) coins · \(quest.xp) XP")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
            }
            Spacer(minLength: Theme.Spacing.xs)
            trailing
        }
        .padding(Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .cardBackground()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var trailing: some View {
        if isClaimed {
            Image(systemName: "checkmark.circle.fill")
                .font(Theme.Icon.large)
                .foregroundStyle(Theme.success)
                .accessibilityLabel("Claimed")
        } else if quest.isComplete {
            Button(action: onClaim) {
                Text("Claim")
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.success, in: .capsule)
                    .contentShape(.capsule)
            }
            .buttonStyle(PressStyle())
        }
    }
}
