import SwiftUI

/// Step 8: the two journal reminders, on by default, with times the person can change.
/// Continue asks for notification permission and schedules them.
struct RemindersStep: View {
    let next: () -> Void
    @Environment(AppModel.self) private var model
    @State private var isWorking = false

    var body: some View {
        StepLayout(title: OnboardingConfig.remindersTitle, subtitle: OnboardingConfig.remindersSubtitle) {
            VStack(spacing: Theme.Spacing.sm) {
                ReminderSlotRow(kind: .journalMorning, label: "After waking up")
                ReminderSlotRow(kind: .journalEvening, label: "Before sleeping")
            }
            Label(OnboardingConfig.remindersFootnote, systemImage: "bell.badge")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        } actions: {
            PrimaryButton(title: "Continue", isLoading: isWorking) {
                Task { await finish() }
            }
        }
    }

    private func finish() async {
        isWorking = true
        defer { isWorking = false }
        if model.reminders.contains(where: \.isOn) {
            _ = await Reminders.requestPermission()
            await Reminders.schedule(model.reminders)
        }
        next()
    }
}
