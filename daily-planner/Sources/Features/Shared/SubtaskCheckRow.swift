import SwiftUI

/// A checklist line that can be ticked from the task card.
struct SubtaskCheckRow: View {
    let subtask: Subtask
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: subtask.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(subtask.isDone ? color : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                Text(subtask.title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(subtask.isDone ? Theme.muted : Theme.ink)
                    .strikethrough(subtask.isDone, color: Theme.muted)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.target)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.99))
        .sensoryFeedback(.selection, trigger: subtask.isDone)
        .accessibilityAddTraits(subtask.isDone ? .isSelected : [])
    }
}
