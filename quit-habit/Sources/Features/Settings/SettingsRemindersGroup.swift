import SwiftUI

/// The daily check-in reminder: on or off, and its time. Asks for permission the first time.
struct SettingsRemindersGroup: View {
    @Environment(AppModel.self) private var model
    @State private var time = Date.now
    @State private var denied = false

    var body: some View {
        @Bindable var model = model
        SettingsGroup(title: "Notifications") {
            SettingsRowLayout(symbol: "bell", title: "Daily check-in reminder", showsDivider: model.reminder.enabled) {
                Toggle("Daily check-in reminder", isOn: $model.reminder.enabled)
                    .labelsHidden()
                    .tint(Theme.accent)
            }
            if model.reminder.enabled {
                SettingsRowLayout(symbol: "clock", title: "Time", showsDivider: false) {
                    DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                }
            }
            if denied {
                FieldMessage(text: "Notifications are off for \(AppConfig.name). Turn them on in the Settings app.", isProblem: true)
                    .padding(.vertical, Theme.Spacing.xs)
            }
        }
        .onAppear { time = model.reminder.date() }
        .onChange(of: model.reminder.enabled) { _, enabled in Task { await update(enabling: enabled) } }
        .onChange(of: time) {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
            model.reminder.hour = parts.hour ?? 9
            model.reminder.minute = parts.minute ?? 0
            Task { await ReminderScheduler.apply(model.reminder, name: model.profile.displayName) }
        }
        .sensoryFeedback(.selection, trigger: model.reminder.enabled)
    }

    private func update(enabling: Bool) async {
        if enabling, !(await ReminderScheduler.requestPermission()) {
            denied = true
            model.reminder.enabled = false
            return
        }
        denied = false
        await ReminderScheduler.apply(model.reminder, name: model.profile.displayName)
    }
}
