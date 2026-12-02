import SwiftData
import SwiftUI

/// The app's own pre-prompt, shown before the system one: what a reminder looks like, when it comes,
/// and "Allow notifications" (the only button that shows the system prompt) or "Not now". When the
/// person said no, now or earlier, the same sheet says so and offers iOS Settings; coming back with
/// notifications allowed turns reminders on and closes it.
struct ReminderPromptSheet: View {
    @State private var mode: ReminderPromptMode

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @State private var isAsking = false

    init(mode: ReminderPromptMode) {
        _mode = State(initialValue: mode)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ReminderPreview(habitName: example.name, time: example.time)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .id(mode)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: primaryTitle, isLoading: isAsking, action: primary)
                Button("Not now") { dismiss() }
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
                    .disabled(isAsking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
        .animation(Motion.step, value: mode)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active, mode == .denied {
                Task { await recheck() }
            }
        }
    }

    private var title: String {
        switch mode {
        case .ask: "A nudge at check-in time"
        case .denied: "Notifications are off"
        }
    }

    private var message: String {
        switch mode {
        case .ask:
            "One reminder per habit, on the days it is due, at its own time. Nothing else is sent. You can turn them off in Settings any time."
        case .denied:
            "\(AppConfig.name) is not allowed to send notifications, so reminders cannot reach you. In iOS Settings, open Notifications and turn on Allow Notifications, then come back."
        }
    }

    private var primaryTitle: String {
        switch mode {
        case .ask: "Allow notifications"
        case .denied: "Open Settings"
        }
    }

    /// The habit the preview shows: the first one with a reminder, else a starter at the check-in time.
    private var example: (name: String, time: String) {
        if let habit = habits.first(where: { $0.reminder != nil }), let reminder = habit.reminder {
            return (habit.name, reminder.formatted)
        }
        let starter = HabitStarters.starters(focus: model.answer("focus")).first
        return (habits.first?.name ?? starter?.name ?? "Your habit", model.checkin.formatted)
    }

    private func primary() {
        switch mode {
        case .ask:
            Task { await ask() }
        case .denied:
            if let url = URL(string: UIApplication.openSettingsURLString) {
                openURL(url)
            }
        }
    }

    /// Shows the system prompt. A yes turns reminders on and closes the sheet; a no turns the sheet
    /// into the denied state in place.
    private func ask() async {
        isAsking = true
        defer { isAsking = false }
        if await ReminderScheduler.requestPermission() {
            await ReminderSetup.enable(model: model, context: context)
            dismiss()
        } else {
            mode = .denied
        }
    }

    /// Back from iOS Settings: if notifications are allowed now, finish the job.
    private func recheck() async {
        guard await ReminderScheduler.access() == .allowed else { return }
        await ReminderSetup.enable(model: model, context: context)
        dismiss()
    }
}
