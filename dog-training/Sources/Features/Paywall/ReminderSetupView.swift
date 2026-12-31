import SwiftUI

/// "Stay on track!": a time and the days for a daily training reminder. "Get reminders" asks iOS
/// for permission (the first time) and schedules them; "Skip" moves on without asking.
struct ReminderSetupView: View {
    let onDone: () -> Void

    @Environment(AppModel.self) private var model
    @State private var draft = TrainingReminder()
    @State private var isAsking = false
    @State private var confirmed = 0
    @State private var notice: Notice?

    var body: some View {
        ReaderLayout(scene: .home, place: 0.7, pose: .bell, page: 0) {
            EmptyView()
        } prop: {
            EmptyView()
        } words: {
            ReaderWords(title: "Stay on track!", text: "A short reminder on training days helps you and \(model.dog.name) keep going.", centered: true) {
                ReminderEditor(reminder: $draft)
                    .card()
            }
        } foot: {
            PrimaryButton(title: "Get reminders", isLoading: isAsking, action: turnOn)
            LinkButton(title: "Skip", action: onDone)
        }
        .onAppear { draft = model.reminder }
        .sensoryFeedback(.success, trigger: confirmed)
        .noticeAlert($notice)
        .onChange(of: notice) { _, now in if now == nil { onDone() } }
    }

    private func turnOn() {
        isAsking = true
        Task {
            let permission = await Reminders.requestPermission()
            var reminder = draft
            reminder.isOn = permission == .granted
            model.reminder = reminder
            if reminder.isOn { confirmed += 1 }
            isAsking = false
            if reminder.isOn {
                onDone()
            } else {
                notice = Notice(title: "Reminders are off", message: "Notifications are not allowed. You can turn them on later in Settings, on \(model.dog.name)'s profile.", pose: .bell)
            }
        }
    }
}
