import SwiftData
import SwiftUI

/// Today: the ring of what is due, and a board of habit keys to hold, ending in an empty socket.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @State private var path: [Habit] = []
    @State private var editor: EditorTarget?
    @State private var prompt: ReminderPromptMode?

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

                    TodayHero(
                        due: due.count,
                        done: doneCount,
                        perfectDays: StreakMath.perfectDayStreak(records, today: today),
                        hasHabits: !habits.isEmpty
                    )

                    if habits.isEmpty {
                        FirstHabits(
                            starters: HabitStarters.starters(focus: model.answer("focus")),
                            onAdd: add,
                            onCreate: { editor = .new }
                        )
                    } else {
                        if due.isEmpty {
                            NothingDue { editor = .new }
                        } else {
                            HabitBoard(
                                habits: due,
                                today: today,
                                showsHint: showsHoldHint,
                                remindersEnabled: model.remindersEnabled,
                                onToggle: toggle,
                                onOpen: { path.append($0) },
                                onAdd: { editor = .new }
                            )
                        }

                        if otherDays > 0 {
                            Text(otherDays == 1 ? "1 more habit on other days" : "\(otherDays) more habits on other days")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }

                        if let time = nudgeTime {
                            ReminderNudge(time: time, onTurnOn: turnOnReminders) {
                                model.reminderNudgeDismissed = true
                            }
                            .transition(.opacity)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.step, value: nudgeTime)
            }
            .background(Theme.background)
            // A solid edge under the status bar, so scrolled keys never sit behind the clock.
            .scrollEdgeEffectStyle(.hard, for: .top)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Habit.self) { habit in
                HabitDetailView(habit: habit)
            }
        }
        .sheet(item: $editor) { target in
            HabitEditorView(target: target, defaultReminder: model.checkin.time)
        }
        .sheet(item: $prompt) { mode in
            ReminderPromptSheet(mode: mode)
        }
        .onChange(of: model.dataGeneration) {
            path.removeAll()
        }
    }

    /// Until the first check-off (and only while nothing has ever been checked off).
    private var showsHoldHint: Bool {
        !model.holdLearned && !habits.contains { !$0.completions.isEmpty }
    }

    /// The reminder time the nudge card offers, or nil when the card should not show.
    private var nudgeTime: String? {
        guard !model.remindersEnabled, !model.reminderNudgeDismissed else { return nil }
        return habits.lazy.compactMap(\.reminder).first?.formatted
    }

    private func turnOnReminders() {
        Task { prompt = await ReminderSetup.begin(model: model, context: context) }
    }

    private func toggle(_ habit: Habit) {
        HabitActions.toggle(habit, in: context)
        model.holdLearned = true
    }

    private func add(_ starter: Starter) {
        HabitActions.add(starter, reminder: model.checkin.time, remindersEnabled: model.remindersEnabled, in: context)
    }
}
