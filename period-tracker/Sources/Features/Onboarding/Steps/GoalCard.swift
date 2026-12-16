import SwiftUI

struct GoalCard: View {
    let goal: Goal
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(goal.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                Mascot(pose: goal.pose, size: Theme.Size.goalArt)
            }
            .padding(.leading, Theme.Spacing.xl)
            .padding(.trailing, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.goalCard)
            .background(isSelected ? Theme.accent : Theme.violetSoft, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
