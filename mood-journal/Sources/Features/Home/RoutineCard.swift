import SwiftUI

/// "Your Routine" on Home: tasks left, the week, the first three tasks and See All.
struct RoutineCard: View {
    let today: RoutineDay
    let activeDays: Set<Date>
    let run: (RoutineEntry) -> Void
    let addTask: () -> Void
    let openDay: (Date) -> Void

    private let preview = 3

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Your Routine") {
                Button(action: addTask) {
                    Label("Add Task", systemImage: "plus")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
                .buttonStyle(PressStyle())
            }
            Text(leftText)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .contentTransition(.numericText())
            WeekStrip(selected: .now, activeDays: activeDays, select: openDay)
            if today.entries.isEmpty {
                Button(action: addTask) {
                    Label("Add your first task", systemImage: "plus.circle.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PressStyle())
            }
            ForEach(today.entries.prefix(preview)) { entry in
                Button { run(entry) } label: { TaskRow(entry: entry) }
                    .buttonStyle(PressStyle())
            }
            if today.entries.count > preview {
                Button { openDay(.now) } label: {
                    Text("See All")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                }
                .buttonStyle(PressStyle())
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.fill.opacity(0.6), in: .rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.quick, value: today.left)
        .sensoryFeedback(.success, trigger: today.left) { old, new in new < old }
    }

    private var leftText: String {
        switch today.left {
        case 0 where !today.entries.isEmpty: "All done for today"
        case 1: "1 task left today"
        default: "\(today.left) tasks left today"
        }
    }
}
