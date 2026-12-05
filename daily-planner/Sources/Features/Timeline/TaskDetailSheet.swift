import SwiftData
import SwiftUI

/// The card that opens from a task: when it is, its checklist and notes, and Delete, Duplicate,
/// Complete and Edit.
struct TaskDetailSheet: View {
    let task: PlannerTask
    /// The day it was opened from; completions of repeating tasks are per day.
    let day: Date?

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmsDelete = false

    var body: some View {
        let done = task.isDone(on: day)
        let color = task.color.color
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack(alignment: .center, spacing: Theme.Spacing.md) {
                    TaskIcon(symbol: task.symbol, color: color, isDone: done)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(when)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        Text(task.title)
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                            .strikethrough(done, color: Theme.muted)
                    }
                }
                if task.repeatRule != .once {
                    Label("Repeats \(task.repeatRule.title.lowercased())", systemImage: "repeat")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                if !task.subtasks.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(task.subtasks) { subtask in
                            SubtaskCheckRow(subtask: subtask, color: color) {
                                var list = task.subtasks
                                if let index = list.firstIndex(where: { $0.id == subtask.id }) {
                                    list[index].isDone.toggle()
                                    task.subtasks = list
                                    TaskActions.save(context)
                                }
                            }
                        }
                    }
                    .card(padding: Theme.Spacing.xs, radius: Theme.Radius.control)
                }
                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .textSelection(.enabled)
                }
                HStack(spacing: Theme.Spacing.sm) {
                    DetailAction(title: "Delete", symbol: "trash", tint: Theme.danger) { confirmsDelete = true }
                    DetailAction(title: "Duplicate", symbol: "plus.square.on.square", tint: Theme.ink) {
                        dismiss()
                        model.editor = .duplicate(task)
                    }
                    DetailAction(title: done ? "Incomplete" : "Complete",
                                 symbol: done ? "arrow.uturn.backward.circle" : "checkmark.circle", tint: color) {
                        TaskActions.toggleDone(task, on: day, context: context)
                    }
                }
                PrimaryButton(title: "Edit Task", fill: color) {
                    dismiss()
                    model.editor = .edit(task)
                }
            }
            .padding(Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.success, trigger: done) { _, new in new }
        .confirmationDialog("Are you sure you want to delete this task?", isPresented: $confirmsDelete,
                            titleVisibility: .visible) {
            Button("Delete Task", role: .destructive) {
                dismiss()
                TaskActions.delete(task, context: context)
            }
        } message: {
            if task.repeatRule != .once {
                Text("This removes every repeat of the task.")
            }
        }
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
    }

    private var when: String {
        let time = task.duration > 0 ? TimeText.range(start: task.startMinute, duration: task.duration)
                                     : TimeText.clock(task.startMinute)
        guard let date = day ?? task.day else { return "Inbox" }
        return "\(TimeText.shortDate(date)), \(time)"
    }
}
