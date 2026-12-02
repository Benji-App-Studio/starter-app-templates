import SwiftUI

/// "Remind me to drink". Switching it on asks for notification permission at that moment (never
/// before); if iOS says no, the switch goes back off and the Settings app is offered.
struct ReminderToggle: View {
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.openURL) private var openURL
    @State private var isOn = false
    @State private var isAsking = false
    @State private var showsBlocked = false

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Remind me to drink")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Text("\(settings.schedule.countText), \(settings.schedule.windowText)")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .tint(Theme.accent)
        .disabled(isAsking)
        .onAppear { isOn = settings.remindersEnabled }
        .onChange(of: settings.remindersEnabled) { _, enabled in isOn = enabled }
        .onChange(of: isOn) { _, wantsOn in
            guard wantsOn != settings.remindersEnabled else { return }
            if wantsOn {
                Task { await turnOn() }
            } else {
                settings.remindersEnabled = false
            }
        }
        .alert("Notifications are off", isPresented: $showsBlocked) {
            Button("Open Settings", action: openSystemSettings)
            Button("Not now", role: .cancel) {}
        } message: {
            Text("Allow notifications for \(AppConfig.name) in the Settings app to get reminders.")
        }
        .sensoryFeedback(.selection, trigger: settings.remindersEnabled)
    }

    private func turnOn() async {
        isAsking = true
        defer { isAsking = false }
        switch await Reminders.requestPermission() {
        case .granted:
            settings.remindersEnabled = true
        case .denied, .needsSettings:
            isOn = false
            showsBlocked = true
        }
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}
