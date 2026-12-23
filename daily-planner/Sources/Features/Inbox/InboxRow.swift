import SwiftUI

/// A to-do waiting in the inbox.
struct InboxRow: View {
    let task: PlannerTask
    let onOpen: () -> Void
    let onToggle: () -> Void

    var body: some View {
        let done = task.isDone(on: nil)
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onOpen) {
                HStack(spacing: Theme.Spacing.sm) {
                    TaskIcon(symbol: task.symbol, color: task.color.color, isDone: done)
                        .scaleEffect(0.8)
                        .frame(width: 38, height: 38)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(subtitle)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        Text(task.title)
                            .font(Theme.Typeface.body.weight(.medium))
                            .foregroundStyle(done ? Theme.muted : Theme.ink)
                            .strikethrough(done, color: Theme.muted)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.99))
            CompletionRing(isDone: done, color: task.color.color, action: onToggle)
        }
        .animation(Motion.check, value: done)
    }

    private var subtitle: String {
        var parts = [DurationText.long(task.duration)]
        if !task.subtasks.isEmpty {
            parts.append("\(task.subtasks.filter(\.isDone).count)/\(task.subtasks.count) subtasks")
        }
        return parts.joined(separator: " · ")
    }
}
