import SwiftUI

/// Reminders: a sample notification, a header card with the switch and Smart or Every time, the
/// window, how often, and which days. Turning them on asks for notification permission; if it was
/// refused, it explains how to allow it.
struct RemindersView: View {
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var access: NotificationAccess = .notAsked
    @State private var showsDenied = false
    @State private var start = Date.now
    @State private var end = Date.now

    var body: some View {
        @Bindable var settings = settings
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                NotificationPreview(title: ReminderConfig.title, message: ReminderConfig.bodies[0])
                    .opacity(settings.remindersEnabled ? 1 : Theme.Opacity.disabled)

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Toggle(isOn: $settings.remindersEnabled) {
                        Text("Reminders")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.accentInk)
                    }
                    .tint(Theme.accent)
                    Picker("Kind", selection: $settings.smartReminders) {
                        Text("Smart").tag(true)
                        Text("Every time").tag(false)
                    }
                    .pickerStyle(.segmented)
                    .disabled(!settings.remindersEnabled)
                    Text(settings.smartReminders
                         ? "Smart reminders stay quiet when you have just had a drink."
                         : "A reminder at every step of the schedule, drink or not.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.opacity)
                        .animation(Motion.quick, value: settings.smartReminders)
                }
                .padding(Theme.Spacing.lg)
                .background(Theme.accentWash, in: .rect(cornerRadius: Theme.Radius.settingsCard))

                if access == .denied && settings.remindersEnabled {
                    Button { openSettings() } label: {
                        Label("Notifications are off for \(AppConfig.name). Tap to allow them in Settings.", systemImage: "exclamationmark.triangle.fill")
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.destructive)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(PressStyle())
                }

                SettingsSection(title: "Schedule") {
                    SettingsRow(title: "From", systemImage: "sunrise.fill", tint: Theme.gold, controlSaysTitle: true) {
                        DatePicker("From", selection: $start, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    SettingsRow(title: "Until", systemImage: "moon.fill", tint: Theme.loaderDeep, controlSaysTitle: true) {
                        DatePicker("Until", selection: $end, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    SettingsRow(title: "Every", systemImage: "timer", tint: Theme.mint, controlSaysTitle: true) {
                        Picker("Every", selection: $settings.reminderInterval) {
                            ForEach(ReminderConfig.intervals, id: \.self) { Text(ReminderSchedule.intervalText($0)).tag($0) }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Days of the week")
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                        .padding(.leading, Theme.Spacing.xs)
                    WeekdayPicker(days: $settings.reminderDays, hapticsOn: settings.haptics)
                }

                Text(summary)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .pickerStyle(.menu)
        .tint(Theme.accentInk)
        .background(Theme.background)
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .task { access = await Reminders.access() }
        .onAppear {
            start = Self.date(settings.reminderStart)
            end = Self.date(settings.reminderEnd)
        }
        .onChange(of: start) { _, date in settings.reminderStart = Self.minutes(date) }
        .onChange(of: end) { _, date in settings.reminderEnd = Self.minutes(date) }
        .onChange(of: settings.remindersEnabled) { _, on in if on { checkPermission() } }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { access = await Reminders.access() } }
        }
        .haptic(.selection, trigger: settings.remindersEnabled, enabled: settings.haptics)
        .haptic(.selection, trigger: settings.smartReminders, enabled: settings.haptics)
        .alert(ReminderConfig.deniedTitle, isPresented: $showsDenied) {
            Button("Open Settings", action: openSettings)
            Button("Not now", role: .cancel) {}
        } message: {
            Text(ReminderConfig.deniedMessage)
        }
    }

    private var summary: String {
        let count = settings.schedule.minutes.count
        guard settings.remindersEnabled else { return "Reminders are off." }
        guard count > 0 else { return "Until must be later than From." }
        return "Up to \(count) reminders a day, \(settings.schedule.windowText.lowercased())."
    }

    private static func date(_ minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }

    private static func minutes(_ date: Date) -> Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// Turning reminders on asks for permission first; refused, the switch goes back off.
    private func checkPermission() {
        Task {
            switch await Reminders.access() {
            case .allowed:
                break
            case .notAsked:
                if !(await Reminders.requestPermission()) { settings.remindersEnabled = false }
            case .denied:
                settings.remindersEnabled = false
                showsDenied = true
            }
            access = await Reminders.access()
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
    }
}
