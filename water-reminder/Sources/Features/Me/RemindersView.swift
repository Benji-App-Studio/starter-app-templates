import SwiftUI

/// When the phone may say something, and when it stays quiet.
struct RemindersView: View {
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var access: NotificationAccess = .notAsked
    @State private var isDenied = false

    var body: some View {
        @Bindable var settings = settings
        SheetPage(title: "Reminders", note: summary) {
            Card(padding: Theme.Spacing.md, spacing: 0) {
                Toggle("Remind me to drink", isOn: $settings.remindersEnabled)
                    .frame(minHeight: Theme.Size.row)
                RowLine()
                Toggle(isOn: $settings.smartReminders) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Only when I forget")
                        Text("Quiet after a drink").font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
                    }
                }
                .frame(minHeight: Theme.Size.row)
                .padding(.vertical, Theme.Spacing.xxs)
            }
            if access == .denied, settings.remindersEnabled {
                Button(action: openSettings) {
                    Card(padding: Theme.Spacing.md) {
                        SettingRow(symbol: "bell.slash.fill", title: "Notifications are off", note: "Tap to allow them in the Settings app.",
                                   color: Theme.danger, opens: "arrow.up.right")
                    }
                }
                .buttonStyle(SinkStyle())
            }
            Card(padding: Theme.Spacing.md, spacing: 0) {
                DatePicker("I wake up at", selection: $settings.startTime, displayedComponents: .hourAndMinute)
                    .frame(minHeight: Theme.Size.row)
                RowLine()
                DatePicker("I go to sleep at", selection: $settings.endTime, displayedComponents: .hourAndMinute)
                    .frame(minHeight: Theme.Size.row)
                RowLine()
                FormRow(title: "Every") {
                    Picker("Every", selection: $settings.reminderInterval) {
                        ForEach(ReminderConfig.intervals, id: \.self) { Text(ReminderSchedule.intervalText($0)).tag($0) }
                    }
                    .rowMenu()
                }
            }
            Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                CardTitle("Days")
                HStack(spacing: 4) {
                    ForEach(weekdays, id: \.self) { day in weekday(day) }
                }
            }
        }
        .font(Theme.Typeface.strong)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accent)
        .task(id: scenePhase) { access = await Reminders.access() }
        .onChange(of: settings.remindersEnabled) { _, isOn in if isOn { ask() } }
        .haptic(.selection, trigger: settings.reminderDays, enabled: settings.haptics)
        .alert(ReminderConfig.deniedTitle, isPresented: $isDenied) {
            Button("Open Settings", action: openSettings)
            Button("Not now", role: .cancel) {}
        } message: {
            Text(ReminderConfig.deniedMessage)
        }
    }

    private var summary: String {
        guard settings.remindersEnabled else { return "Reminders are off." }
        return "Up to \(settings.schedule.minutes.count) a day, \(settings.schedule.windowText). None after your glass is full."
    }

    private var weekdays: [Int] {
        let first = Calendar.current.firstWeekday
        return (0..<7).map { (first - 1 + $0) % 7 + 1 }
    }

    private func weekday(_ day: Int) -> some View {
        let isOn = settings.reminderDays.contains(day)
        return Button {
            // One day always stays, or the switch above would mean nothing.
            if isOn, settings.reminderDays.count > 1 { settings.reminderDays.remove(day) } else { settings.reminderDays.insert(day) }
        } label: {
            Text(Calendar.current.veryShortStandaloneWeekdaySymbols[day - 1])
                .font(Theme.Typeface.strong)
                .foregroundStyle(isOn ? Theme.onAccent : Theme.secondary)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isOn ? Theme.accent : Theme.well, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(SinkStyle())
        .animation(Motion.quick, value: isOn)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel(Calendar.current.standaloneWeekdaySymbols[day - 1])
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func ask() {
        Task {
            switch await Reminders.access() {
            case .allowed: break
            case .notAsked:
                if !(await Reminders.requestPermission()) { settings.remindersEnabled = false }
            case .denied:
                settings.remindersEnabled = false
                isDenied = true
            }
            access = await Reminders.access()
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
    }
}
