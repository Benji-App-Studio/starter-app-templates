import SwiftUI

/// A daily quest on the finish summary: its symbol, title, a bar and the count, ticked when done.
struct QuestProgressRow: View {
    let quest: Quest

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: quest.isComplete ? "checkmark.circle.fill" : quest.symbol)
                .font(Theme.Icon.large)
                .foregroundStyle(quest.isComplete ? Theme.success : Theme.gold)
                .frame(width: Theme.Size.iconCell)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack {
                    Text(quest.title)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text("\(min(quest.progress, quest.target))/\(quest.target)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
                FillBar(value: quest.fraction, tint: quest.isComplete ? Theme.success : Theme.gold, height: Theme.Size.xxsBar)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(quest.title), \(min(quest.progress, quest.target)) of \(quest.target)\(quest.isComplete ? ", done" : "")")
    }
}
