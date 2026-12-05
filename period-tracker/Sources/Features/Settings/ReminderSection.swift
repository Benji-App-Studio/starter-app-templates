import SwiftUI

/// Reminder toggles. Turning one on asks for notification permission the first time; if iOS says
/// no, the toggle goes back off and a row offers the system Settings.
struct ReminderSection: View {
    @Binding var notice: Notice?
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @State private var permission: NotificationPermission?

    var body: some View {
        @Bindable var model = model
        Section {
            Toggle("Period is coming", isOn: $model.periodReminder)
            if model.periodReminder {
                Stepper(model.periodLeadDays == 0 ? "On the day" : model.periodLeadDays == 1 ? "1 day before" : "\(model.periodLeadDays) days before",
                        value: $model.periodLeadDays, in: 0...5)
            }
            if model.showsFertilityLine {
                Toggle("Fertile window starts", isOn: $model.fertileReminder)
            }
            Toggle("Daily log reminder", isOn: $model.dailyLogReminder)
            if model.dailyLogReminder {
                Picker("Time", selection: $model.reminderHour) {
                    ForEach(6...23, id: \.self) { hour in
                        Text(Self.hourLabel(hour)).tag(hour)
                    }
                }
            }
            if permission == .needsSettings || permission == .denied {
                Button("Allow notifications in Settings", systemImage: "gear") {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                        openURL(url)
                    }
                }
            }
        } header: {
            Text("Reminders")
        } footer: {
            Text("Reminders are scheduled on this phone from your predictions.")
        }
        .task { permission = await Reminders.currentPermission() }
        .onChange(of: model.periodReminder) { _, on in if on { ensurePermission { model.periodReminder = false } } }
        .onChange(of: model.fertileReminder) { _, on in if on { ensurePermission { model.fertileReminder = false } } }
        .onChange(of: model.dailyLogReminder) { _, on in if on { ensurePermission { model.dailyLogReminder = false } } }
    }

    private func ensurePermission(revert: @escaping () -> Void) {
        Task {
            let result = await Reminders.requestPermission()
            permission = result
            if result != .granted {
                revert()
                notice = Notice(
                    title: "Notifications are off",
                    message: "Allow notifications for \(AppConfig.name) in Settings to get reminders."
                )
            }
        }
    }

    private static func hourLabel(_ hour: Int) -> String {
        let date = DayKey.calendar.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now
        return date.formatted(.dateTime.hour().minute())
    }
}
