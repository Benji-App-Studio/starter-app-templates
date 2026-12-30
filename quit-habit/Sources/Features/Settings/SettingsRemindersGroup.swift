import SwiftUI

/// The daily check-in reminder: on or off, and its time. Asks for permission the first time.
struct SettingsRemindersGroup: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var time = Date.now
    @State private var denied = false

    var body: some View {
        @Bindable var model = model
        SettingsGroup(title: "Notifications") {
            SettingsRowLayout(symbol: "bell", title: "Daily check-in reminder", showsDivider: model.reminder.enabled) {
                Toggle("Daily check-in reminder", isOn: $model.reminder.enabled)
                    .labelsHidden()
                    .tint(Theme.accent)
                    .disabled(denied)
            }
            if model.reminder.enabled, !denied {
                SettingsRowLayout(symbol: "clock", title: "Time", showsDivider: false) {
                    DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                }
            }
            if denied {
                FieldMessage(text: "Notifications are off for \(AppConfig.name), so no reminder can reach you.", isProblem: true)
                    .padding(.top, Theme.Spacing.xs)
                QuietButton(title: "Open iOS Settings", action: openSettings)
            }
        }
        .onAppear { time = model.reminder.date() }
        // The switch follows the real permission, also after a visit to iOS Settings.
        .task(id: scenePhase) { denied = await ReminderScheduler.isDenied() }
        .onChange(of: model.reminder.enabled) { _, enabled in
            guard enabled else { return }
            Task {
                guard !(await ReminderScheduler.requestPermission()) else { return }
                denied = true
                model.reminder.enabled = false
            }
        }
        .onChange(of: time) {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
            model.reminder.hour = parts.hour ?? 9
            model.reminder.minute = parts.minute ?? 0
        }
        .sensoryFeedback(.selection, trigger: model.reminder.enabled)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}
