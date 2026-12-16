import SwiftUI

/// Reading days and time. Continue saves them as the first reminder and shows the system
/// notification prompt; the reminder stays saved either way and rings once notifications are on.
struct ScheduleStep: View {
    let step: OnboardingStep
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @State private var weekdays = OnboardingConfig.defaultWeekdays
    @State private var time = Calendar.current.date(bySettingHour: OnboardingConfig.defaultHour, minute: 0, second: 0, of: .now) ?? .now
    @State private var isAsking = false
    @State private var isPickingTime = false

    var body: some View {
        StepScaffold(spacing: Theme.Spacing.lg) {
            VStack(spacing: -Theme.Spacing.md) {
                NotificationPreview()
                    .zIndex(1)
                Mascot(pose: .bell, size: Theme.Size.stepArt)
            }
            VStack(spacing: Theme.Spacing.xs) {
                Text("Reading schedule")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(step.text)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            WeekdayPicker(weekdays: $weekdays)
            Button { isPickingTime = true } label: {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "clock")
                        .foregroundStyle(Theme.accent)
                    Text(time, format: .dateTime.hour().minute())
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.muted)
                }
                .font(Theme.Typeface.stat)
                .padding(.horizontal, Theme.Spacing.xl)
                .frame(minHeight: Theme.Size.primaryButton)
                .background(Theme.surface, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline) }
                .contentShape(.capsule)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Reading time")
            .accessibilityValue(Text(time, format: .dateTime.hour().minute()))
            .accessibilityHint("Opens the time picker")
        } footer: {
            PrimaryButton(title: "Continue", isLoading: isAsking, isEnabled: !weekdays.isEmpty, action: save)
        }
        .onAppear(perform: restore)
        .sheet(isPresented: $isPickingTime) { TimeWheelSheet(time: $time) }
    }

    private func restore() {
        guard let slot = model.reminders.first, !slot.weekdays.isEmpty else { return }
        weekdays = slot.weekdays
        time = slot.time
    }

    private func save() {
        var slot = model.reminders.first ?? ReminderSlot(id: 0)
        slot.weekdays = weekdays
        slot.time = time
        slot.isOn = true
        model.reminders[0] = slot
        isAsking = true
        Task {
            if await Reminders.permission() == .notAsked {
                _ = await Reminders.requestPermission()
            }
            await Reminders.sync(model.reminders)
            isAsking = false
            onNext()
        }
    }
}
