import SwiftUI

/// "Remind me to drink". Switching it on never shows the system prompt cold: with permission already
/// given it turns on at once; otherwise the switch goes back off and the app's own pre-prompt (or,
/// when iOS is blocking notifications, the denied state with Open Settings) opens. While reminders
/// are on but iOS blocks them, a line under the switch says so.
struct ReminderToggle: View {
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    /// Mirrors `settings.remindersEnabled`; a flip to on is checked before it sticks.
    @State private var isOn = false
    @State private var isChecking = false
    @State private var access: NotificationAccess?
    @State private var prompt: ReminderPromptMode?

    private var isBlocked: Bool { settings.remindersEnabled && access == .denied }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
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
            .disabled(isChecking)

            if isBlocked {
                ReminderBlockedLine(onOpenSettings: openSystemSettings)
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: isBlocked)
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
        // Read again whenever the app comes back, in case notifications were changed in Settings.
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            let current = await Reminders.access()
            access = current
            // Back from the Settings app with notifications allowed: finish turning reminders on.
            if prompt == .denied, current == .allowed {
                settings.remindersEnabled = true
                prompt = nil
            }
        }
        .sheet(item: $prompt, onDismiss: refreshAccess) { mode in
            ReminderPromptSheet(mode: mode)
        }
        .sensoryFeedback(.selection, trigger: settings.remindersEnabled)
    }

    private func turnOn() async {
        isChecking = true
        defer { isChecking = false }
        let current = await Reminders.access()
        access = current
        switch current {
        case .allowed:
            settings.remindersEnabled = true
        case .notAsked:
            isOn = false
            prompt = .ask
        case .denied:
            isOn = false
            prompt = .denied
        }
    }

    private func refreshAccess() {
        Task { access = await Reminders.access() }
    }

    private func openSystemSettings() {
        if let url = SystemSettings.url {
            openURL(url)
        }
    }
}
