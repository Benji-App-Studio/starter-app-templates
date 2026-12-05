import SwiftUI

/// One task on the timeline: its start time, a capsule as tall as the task is long, the time
/// range and title, and the completion ring.
struct TaskRow: View {
    let task: PlannerTask
    let day: Date
    let showsConnector: Bool
    let onOpen: () -> Void
    let onToggle: () -> Void

    var body: some View {
        let done = task.isDone(on: day)
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            TimeColumn(minute: task.startMinute, endMinute: task.duration > 0 ? task.endMinute : nil)
            VStack(spacing: 0) {
                TaskIcon(symbol: task.symbol, color: task.color.color,
                         height: CGFloat(task.duration) * Theme.Size.pointsPerMinute, isDone: done)
                if showsConnector {
                    DashedConnector(color: task.color.color.opacity(0.5))
                        .frame(height: Theme.Spacing.lg)
                }
            }
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(task.duration > 0 ? TimeText.range(start: task.startMinute, duration: task.duration)
                                           : TimeText.clock(task.startMinute))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                    Text(task.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(done ? Theme.muted : Theme.ink)
                        .strikethrough(done, color: Theme.muted)
                        .multilineTextAlignment(.leading)
                    if !task.subtasks.isEmpty {
                        let finished = task.subtasks.filter(\.isDone).count
                        Label("\(finished)/\(task.subtasks.count)", systemImage: "checklist")
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: Theme.Size.capsule, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.99))
            .accessibilityHint("Shows details")
            CompletionRing(isDone: done, color: task.color.color, action: onToggle)
                .padding(.top, 1)
        }
        .animation(Motion.check, value: done)
    }
}
