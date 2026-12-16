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
                    WeekStrip(selected: day, activeDays: active, progress: { date in
                        RoutineDay(day: date, tasks: tasks, logs: logs, checkIns: checkIns, journals: journals,
                                   records: records).progress
                    }) { day = DayMath.start($0) }
                    Label(leftText(routine), systemImage: "scope")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .padding(.top, Theme.Spacing.xs)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
            }
            Section {
                ForEach(routine.entries) { entry in
                    Button { run(entry) } label: { TaskRow(entry: entry, isFuture: day > DayMath.start(.now)) }
                        .buttonStyle(PressStyle())
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: Theme.Spacing.xxs, leading: Theme.Spacing.gutter,
                                                  bottom: Theme.Spacing.xxs, trailing: Theme.Spacing.gutter))
                        .disabled(day > DayMath.start(.now))
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button("Delete", systemImage: "trash.fill", role: .destructive) { deleting = entry.task }
                            Button("Edit", systemImage: "pencil") { editing = entry.task }
                                .tint(Theme.secondary)
                            Button(entry.skipped ? "Unskip" : "Skip", systemImage: "forward.end.fill") { skip(entry) }
                                .tint(Theme.secondary.opacity(0.7))
                        }
                }
            }
            Section {
                AddTaskRow { addsTask = true }
                .listRowSeparator(.hidden)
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
        .centeredDialog(isPresented: deleteBinding, title: "Delete this task?",
                        message: "It'll be removed from your routine, but your past progress stays saved.",
                        actions: [DialogAction(title: "Cancel", role: .cancel),
                                  DialogAction(title: "Delete", role: .destructive) { deleteTask() }])
    }

    private var title: String {
        let date = day.formatted(.dateTime.month(.wide).day().year())
        return DayMath.isSameDay(day, .now) ? "Today, \(date)" : date
    }

    private func leftText(_ routine: RoutineDay) -> String {
        let isToday = DayMath.isSameDay(day, .now)
        if day > DayMath.start(.now) {
            return routine.entries.count == 1 ? "1 task planned" : "\(routine.entries.count) tasks planned"
        }
        if !routine.entries.isEmpty && routine.left == 0 { return isToday ? "All done for today" : "All done" }
        let suffix = isToday ? " today" : ""
        return routine.left == 1 ? "1 task left\(suffix)" : "\(routine.left) tasks left\(suffix)"
    }

    private var deleteBinding: Binding<Bool> {
        Binding { deleting != nil } set: { if !$0 { deleting = nil } }
    }

    private func deleteTask() {
        guard let deleting else { return }
        RoutineLogger.delete(deleting, in: context)
        toasts.show("Routine updated")
    }

    private func run(_ entry: RoutineEntry) {
        sheet = RoutineRunner.run(entry, on: day, model: model, context: context, toasts: toasts)
    }

    private func skip(_ entry: RoutineEntry) {
        RoutineLogger.toggleSkip(entry.task, on: day, in: context)
    }
}
