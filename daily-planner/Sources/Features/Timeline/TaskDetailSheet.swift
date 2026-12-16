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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let done = task.isDone(on: day)
        let color = task.color.color
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack(spacing: Theme.Spacing.xs) {
                            Image(systemName: task.symbol)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(color)
                                .accessibilityHidden(true)
                            Text(when)
                                .font(Theme.Typeface.subheadline)
                                .foregroundStyle(Theme.secondary)
                        }
                        Text(task.title)
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                            .strikethrough(done, color: Theme.muted)
                    }
                    Spacer(minLength: 0)
                    SheetCloseButton { dismiss() }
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
                actionsLayout {
                    DetailAction(title: "Delete", symbol: "trash", tint: Theme.danger) { confirmsDelete = true }
                    DetailAction(title: "Duplicate", symbol: "plus.square.on.square", tint: model.tint) {
                        dismiss()
                        model.editor = .duplicate(task)
                    }
                    DetailAction(title: done ? "Incomplete" : "Complete",
                                 symbol: done ? "arrow.uturn.backward.circle" : "checkmark.circle", tint: color) {
                        TaskActions.toggleDone(task, on: day, context: context)
                    }
                }
                Button {
                    dismiss()
                    model.editor = .edit(task)
                } label: {
                    Label("Edit Task", systemImage: "pencil")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(model.tint)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Theme.sunk, in: .rect(cornerRadius: Theme.Radius.control))
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            .padding(Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
        }
        .background(Theme.background)
        // A bare task gets a card that fits it; a checklist or notes get room to grow.
        .presentationDetents(task.subtasks.isEmpty && task.notes.isEmpty && !typeSize.isAccessibilitySize
                             ? [.height(320), .large] : [.medium, .large])
        .presentationCornerRadius(Theme.Radius.sheet)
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

    /// Three tiles in a row, or stacked rows at accessibility text sizes.
    private var actionsLayout: AnyLayout {
        typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
                                     : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
    }

    private var when: String {
        let time = task.duration > 0 ? TimeText.range(start: task.startMinute, duration: task.duration)
                                     : TimeText.clock(task.startMinute)
        guard let date = day ?? task.day else { return "Inbox" }
        return "\(TimeText.shortDate(date)), \(time)"
    }
}
