import SwiftUI

/// One step of the welcome checklist: its title, then a green check when done or an arrow that does
/// the step. The next step to do carries a green bar on its leading edge.
struct WelcomeStepRow: View {
    let quest: Quest
    let isCurrent: Bool
    let action: (() -> Void)?

    var body: some View {
        Button {
            action?()
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: quest.symbol)
                    .font(Theme.Icon.row)
                    .foregroundStyle(quest.isComplete ? Theme.success : Theme.muted)
                    .frame(width: Theme.Size.iconCell)
                    .accessibilityHidden(true)
                Text(quest.title)
                    .font(Theme.Typeface.body.weight(isCurrent ? .semibold : .regular))
                    .foregroundStyle(quest.isComplete ? Theme.muted : Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: quest.isComplete ? "checkmark.circle.fill" : "chevron.right.circle")
                    .font(Theme.Icon.large)
                    .foregroundStyle(quest.isComplete ? Theme.success : Theme.ink)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.row)
            .background(isCurrent ? Theme.successTint : .clear)
            .overlay(alignment: .leading) {
                if isCurrent {
                    Rectangle().fill(Theme.success).frame(width: Theme.Spacing.xxs)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(quest.isComplete || action == nil)
        .accessibilityLabel(quest.title)
        .accessibilityValue(quest.isComplete ? "Done" : "To do")
    }
}
