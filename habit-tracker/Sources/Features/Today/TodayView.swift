import SwiftData
import SwiftUI

/// Today: the ring of what is due, and a board of habit keys to hold.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @State private var path: [Habit] = []
    @State private var editor: EditorTarget?

    private let columns = [
        GridItem(.flexible(), spacing: Theme.Spacing.sm),
        GridItem(.flexible(), spacing: Theme.Spacing.sm),
    ]

    var body: some View {
        let today = Date.now
        let records = habits.map(\.record)
        let due = habits.filter { StreakMath.isScheduled($0.record, on: today) }
        let doneCount = due.count { $0.isDone(on: today) }
        let otherDays = habits.count - due.count

        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ScreenHeader(title: "Today", subtitle: today.formatted(.dateTime.weekday(.wide).month(.wide).day())) {
                        AddHabitButton { editor = .new }
                    }

                    if habits.isEmpty {
                        FirstHabits(
                            starters: HabitStarters.starters(focus: model.answer("focus")),
                            onAdd: add,
                            onCreate: { editor = .new }
                        )
                    } else {
                        TodayHero(
                            due: due.count,
                            done: doneCount,
                            perfectDays: StreakMath.perfectDayStreak(records, today: today)
                        )

                        if due.isEmpty {
                            Text("Nothing is due today. Your habits are back on their next scheduled day.")
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.secondary)
                                .padding(Theme.Spacing.md)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.key))
                        } else {
                            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                                ForEach(due) { habit in
                                    HabitTile(
                                        habit: habit,
                                        isDone: habit.isDone(on: today),
                                        streak: StreakMath.stats(for: habit.record, today: today).currentStreak,
                                        onToggle: { HabitActions.toggle(habit, in: context) },
                                        onOpen: { path.append(habit) }
                                    )
                                }
                            }
                        }

                        if otherDays > 0 {
                            Text(otherDays == 1 ? "1 more habit on other days" : "\(otherDays) more habits on other days")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Habit.self) { habit in
                HabitDetailView(habit: habit)
            }
        }
        .sheet(item: $editor) { target in
            HabitEditorView(target: target, defaultReminder: model.checkin.time)
        }
        .onChange(of: model.dataGeneration) {
            path.removeAll()
        }
    }

    private func add(_ starter: Starter) {
        HabitActions.add(starter, reminder: model.checkin.time, remindersEnabled: model.remindersEnabled, in: context)
    }
}
