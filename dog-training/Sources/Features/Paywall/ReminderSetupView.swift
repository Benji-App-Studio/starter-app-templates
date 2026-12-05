import SwiftUI

/// "Stay on track!": a time and the days for a daily training reminder. "Get reminders" asks iOS
/// for permission (the first time) and schedules them; "Skip" moves on without asking. Takes the
/// place of the reference's account wall and invite code, which need a server.
struct ReminderSetupView: View {
    let onDone: () -> Void

    @Environment(AppModel.self) private var model
    @State private var draft = TrainingReminder()
    @State private var isAsking = false
    @State private var confirmed = 0

    var body: some View {
        StepScaffold(title: "Stay on track!", subtitle: "A short reminder on training days helps you and \(model.dog.name) keep going.", centered: true) {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .bell, size: Theme.Size.stepArt)
                ReminderEditor(reminder: $draft)
            }
        } footer: {
            PrimaryButton(title: "Get reminders", isLoading: isAsking, isEnabled: !draft.weekdays.isEmpty, action: turnOn)
            LinkButton(title: "Skip", action: onDone)
        }
        .onAppear { draft = model.reminder }
        .sensoryFeedback(.success, trigger: confirmed)
    }

    private func turnOn() {
        isAsking = true
        Task {
            let permission = await Reminders.requestPermission()
            var reminder = draft
            reminder.isOn = permission == .granted
            model.reminder = reminder
            await Reminders.applyTraining(reminder, dogName: model.dog.name)
            if reminder.isOn { confirmed += 1 }
            isAsking = false
            onDone()
        }
    }
}
