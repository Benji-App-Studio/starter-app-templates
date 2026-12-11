import SwiftUI

/// A daily nudge with that day's prompt. Scheduled on the phone; nothing is sent anywhere.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @State private var time = Date.now
    @State private var denied = false

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Toggle("Daily prompt reminder", isOn: $model.remindersOn)
                if model.remindersOn {
                    DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                }
            } footer: {
                Text("One notification a day with that day's drawing prompt.")
            }
            if denied {
                Section {
                    Button("Allow notifications in Settings", systemImage: "gear") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                } footer: {
                    Text("Notifications are off for \(AppConfig.name), so the reminder cannot be shown.")
                }
            }
        }
        .tint(Theme.accent)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Reminder")
        .animation(Motion.quick, value: model.remindersOn)
        .onAppear {
            time = Calendar.current.date(bySettingHour: model.reminderMinutes / 60, minute: model.reminderMinutes % 60, second: 0, of: .now) ?? .now
        }
        .onChange(of: model.remindersOn) { _, isOn in
            if isOn { schedule() } else { Reminders.cancel() }
        }
        .onChange(of: time) { _, newTime in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newTime)
            model.reminderMinutes = (parts.hour ?? 19) * 60 + (parts.minute ?? 0)
            if model.remindersOn { schedule() }
        }
    }

    private func schedule() {
        Task {
            let ok = await Reminders.schedule(minutes: model.reminderMinutes)
            denied = !ok
            if !ok { model.remindersOn = false }
        }
    }
}
