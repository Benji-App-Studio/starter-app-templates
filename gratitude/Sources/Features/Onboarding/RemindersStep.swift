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

/// A toggle with a time, bound to one reminder slot in `AppModel`.
struct ReminderSlotRow: View {
    let kind: ReminderSlot.Kind
    let label: String
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let index = model.slotIndex(kind)
        let isOn = model.reminders[index].isOn
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Toggle(isOn: $model.reminders[index].isOn) {
                Label(label.uppercased(), systemImage: kind.symbol)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.secondary)
            }
            .tint(Theme.success)
            DatePicker("Time", selection: $model.reminders[index].time, displayedComponents: .hourAndMinute)
                .font(Theme.Typeface.body.weight(.medium))
                .foregroundStyle(Theme.ink)
                .disabled(!isOn)
                .opacity(isOn ? 1 : 0.5)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
        .animation(Motion.quick, value: isOn)
        .sensoryFeedback(.selection, trigger: isOn)
    }
}
