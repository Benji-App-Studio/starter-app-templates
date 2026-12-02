import SwiftData
import SwiftUI

/// The habit screen: its streak, a hold key for today, the numbers, a year of dots and its schedule.
struct HabitDetailContent: View {
    let habit: Habit

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editor: EditorTarget?
    @State private var confirmsDelete = false
    @State private var prompt: ReminderPromptMode?

    var body: some View {
        let today = Date.now
        let record = habit.record
        let stats = StreakMath.stats(for: record, today: today)
        let dueToday = StreakMath.isScheduled(record, on: today)
        let doneToday = StreakMath.isDone(record, on: today)

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                HeroNumber(
                    value: stats.currentStreak,
                    label: "day streak",
                    caption: StreakCaption.text(
                        streak: stats.currentStreak,
                        dueToday: dueToday,
                        doneToday: doneToday,
                        nextDue: StreakMath.nextDue(record, after: today)
                    )
                )

                if dueToday {
                    HoldCard(habit: habit, isDone: doneToday, onToggle: toggleToday)
                }

                StatRow {
                    StatTile(value: stats.bestStreak.formatted(), label: "best streak")
                    StatTile(value: stats.rate30.formatted(.percent.precision(.fractionLength(0))), label: "last 30 days")
                    StatTile(value: stats.total.formatted(), label: "check-ins")
                }

                CardSection(title: "This year") {
                    YearGrid(record: record, today: today)
                }

                ScheduleList(
                    days: habit.daySet,
                    reminder: habit.reminder,
                    remindersEnabled: model.remindersEnabled,
                    onTurnOn: turnOnReminders
                )

                Button("Delete habit", systemImage: "trash", role: .destructive) {
                    confirmsDelete = true
                }
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.danger)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .confirmationDialog("Delete \(habit.name)?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: delete)
                } message: {
                    Text("Its check-ins and streak go with it.")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle(habit.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit", systemImage: "pencil") { editor = .edit(habit) }
            }
        }
        .sheet(item: $editor) { target in
            HabitEditorView(target: target, defaultReminder: model.checkin.time)
        }
        .sheet(item: $prompt) { mode in
            ReminderPromptSheet(mode: mode)
        }
    }

    private func turnOnReminders() {
        Task { prompt = await ReminderSetup.begin(model: model, context: context) }
    }

    private func toggleToday() {
        HabitActions.toggle(habit, in: context)
        model.holdLearned = true
    }

    /// Leaves the screen first, then deletes once the pop has finished, so nothing reads the gone habit.
    private func delete() {
        let habit = habit
        let context = context
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.popSettle)
            HabitActions.delete(habit, in: context)
        }
    }
}
