import SwiftData
import SwiftUI

/// One day of the routine: the date, the week, every task with Skip, Edit and Delete on swipe, and
/// Add Task.
struct RoutineView: View {
    @Environment(AppModel.self) private var model
    @Environment(ToastCenter.self) private var toasts
    @Environment(\.modelContext) private var context
    @Query(sort: \RoutineTask.createdAt) private var tasks: [RoutineTask]
    @Query private var logs: [RoutineLog]
    @Query private var checkIns: [CheckIn]
    @Query private var journals: [JournalEntry]
    @Query private var records: [TestRecord]
    @State private var day: Date
    @State private var sheet: ActivitySheet?
    @State private var editing: RoutineTask?
    @State private var deleting: RoutineTask?
    @State private var addsTask = false

    init(initialDay: Date) {
        _day = State(initialValue: DayMath.start(initialDay))
    }

    var body: some View {
        let routine = RoutineDay(day: day, tasks: tasks, logs: logs, checkIns: checkIns, journals: journals, records: records)
        let active = Streak(days: StreakSource.days(checkIns: checkIns, journals: journals, logs: logs, tests: records)).activeDays
        List {
            Section {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    WeekStrip(selected: day, activeDays: active) { day = DayMath.start($0) }
                    Text(routine.left == 1 ? "1 task left" : "\(routine.left) tasks left")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText())
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
            }
            Section {
                if routine.entries.isEmpty {
                    Text("Nothing planned for this day.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .listRowBackground(Color.clear)
                }
                ForEach(routine.entries) { entry in
                    Button { run(entry) } label: { TaskRow(entry: entry) }
                        .buttonStyle(PressStyle())
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: Theme.Spacing.xxs, leading: Theme.Spacing.gutter,
                                                  bottom: Theme.Spacing.xxs, trailing: Theme.Spacing.gutter))
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button("Delete", systemImage: "trash", role: .destructive) { deleting = entry.task }
                            Button("Edit", systemImage: "pencil") { editing = entry.task }
                                .tint(Theme.plum)
                            Button(entry.skipped ? "Unskip" : "Skip", systemImage: "forward.fill") { skip(entry) }
                                .tint(Theme.gold)
                        }
                }
            }
            Section {
                Button { addsTask = true } label: {
                    Label("Add Task", systemImage: "plus")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PressStyle())
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .animation(Motion.quick, value: routine.left)
        .sensoryFeedback(.success, trigger: routine.left) { old, new in new < old }
        .activitySheet($sheet)
        .sheet(item: $editing) { task in
            TaskEditorView(mode: .edit(task)).toastHost()
        }
        .sheet(isPresented: $addsTask) {
            AddTaskView().toastHost()
        }
        .confirmationDialog("Delete this task?", isPresented: deleteBinding, titleVisibility: .visible, presenting: deleting) { task in
            Button("Delete", role: .destructive) {
                RoutineLogger.delete(task, in: context)
                toasts.show("Routine updated")
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("It'll be removed from your routine, but your past progress stays saved.")
        }
    }

    private var title: String {
        let date = day.formatted(.dateTime.month(.wide).day().year())
        return DayMath.isSameDay(day, .now) ? "Today, \(date)" : date
    }

    private var deleteBinding: Binding<Bool> {
        Binding { deleting != nil } set: { if !$0 { deleting = nil } }
    }

    private func run(_ entry: RoutineEntry) {
        sheet = RoutineRunner.run(entry, on: day, model: model, context: context, toasts: toasts)
    }

    private func skip(_ entry: RoutineEntry) {
        RoutineLogger.toggleSkip(entry.task, on: day, in: context)
    }
}
