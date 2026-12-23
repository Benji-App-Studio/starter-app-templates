import SwiftData
import SwiftUI

/// The Inbox tab: to-dos with no time yet. Swipe right to plan one for today, left to delete.
struct InboxView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<PlannerTask> { $0.day == nil }, sort: \PlannerTask.createdAt)
    private var tasks: [PlannerTask]

    @State private var detail: PlannerTask?
    @State private var showsDone = false
    @State private var deletes = 0
    @State private var planned = 0
    @State private var added = 0

    var body: some View {
        let open = tasks.filter { !$0.isDone(on: nil) }
        let done = tasks.filter { $0.isDone(on: nil) }
        List {
            Section {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Inbox")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    QuickAddField(onAdd: add)
                }
                // The list margin is 16pt; 4 more puts the title and field on the 20pt gutter the Timeline
                // uses.
                .listRowInsets(EdgeInsets(top: Theme.Spacing.xs, leading: Theme.Spacing.xxs,
                                          bottom: Theme.Spacing.md, trailing: Theme.Spacing.xxs))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            if tasks.isEmpty {
                EmptyInbox { model.editor = .new(day: nil, start: nil) }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            } else {
                Section {
                    ForEach(open) { task in
                        row(task)
                    }
                } header: {
                    if !open.isEmpty { Text("\(open.count) to do") }
                }
                if !done.isEmpty {
                    Section {
                        if showsDone {
                            ForEach(done) { task in row(task) }
                        }
                    } header: {
                        Button {
                            withAnimation(Motion.step) { showsDone.toggle() }
                        } label: {
                            HStack {
                                Text("Done (\(done.count))")
                                Image(systemName: "chevron.down")
                                    .rotationEffect(.degrees(showsDone ? 0 : -90))
                            }
                            .frame(minHeight: Theme.Size.target)
                            .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            Color.clear
                .frame(height: Theme.Size.fab)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .animation(Motion.step, value: tasks.map(\.completedKeys))
        .sheet(item: $detail) { task in
            TaskDetailSheet(task: task, day: nil)
        }
        .sensoryFeedback(.success, trigger: planned)
        .sensoryFeedback(.impact(weight: .light), trigger: added)
        .sensoryFeedback(.warning, trigger: deletes)
        .sensoryFeedback(.selection, trigger: showsDone)
    }

    private func row(_ task: PlannerTask) -> some View {
        InboxRow(task: task) {
            detail = task
        } onToggle: {
            TaskActions.toggleDone(task, on: nil, context: context)
        }
        .listRowBackground(Theme.surface)
        .swipeActions(edge: .leading) {
            Button { plan(task, days: 0) } label: { Label("Today", systemImage: "calendar.badge.plus") }
                .tint(model.tint)
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) { deletes += 1; TaskActions.delete(task, context: context) } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .contextMenu {
            Button { plan(task, days: 0) } label: { Label("Plan for today", systemImage: "sun.max") }
            Button { plan(task, days: 1) } label: { Label("Plan for tomorrow", systemImage: "sunrise") }
            Button { model.editor = .edit(task) } label: { Label("Edit", systemImage: "pencil") }
            Button(role: .destructive) { deletes += 1; TaskActions.delete(task, context: context) } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func add(_ title: String) {
        let task = PlannerTask(title: title, symbol: TaskSymbols.guess(for: title), color: model.themeColor,
                               day: nil, startMinute: 9 * 60, duration: 15)
        task.alerts = model.defaultAlerts
        context.insert(task)
        TaskActions.save(context)
        added += 1
    }

    private func plan(_ task: PlannerTask, days: Int) {
        let day = PlanDay.adding(days, to: PlanDay.today)
        TaskActions.plan(task, on: day, context: context)
        model.selectedDay = day
        planned += 1
    }
}
