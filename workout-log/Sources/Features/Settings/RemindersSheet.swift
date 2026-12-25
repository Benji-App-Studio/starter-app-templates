import SwiftUI
import UserNotifications

/// Workout previews on training days: the switch, the time, the days, and what to do when the system
/// has Setlog's notifications turned off. Opened from the bell on the tab headers and from Settings.
struct RemindersSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var isOn = false
    @State private var time = Date.now
    @State private var days: Set<Int> = []
    @State private var denied = false

    /// Weekday numbers (1 = Sunday … 7 = Saturday) in Monday-first order.
    private static let weekOrder = [2, 3, 4, 5, 6, 7, 1]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    MascotBubble(
                        text: isOn ? "Deal. I'll tap you on the shoulder before each session." : "Want a heads-up before you train?",
                        pose: isOn ? .thumbs : .talk
                    )
                    if denied {
                        deniedNote
                            .transition(.opacity)
                    }
                    TablePanel {
                        Toggle(isOn: $isOn) {
                            SettingsLabel(title: "Workout previews", detail: "Your next session, at the time you pick", symbol: "bell.badge")
                        }
                        .tint(Theme.select)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.row)
                        TableDivider()
                        DatePicker(selection: $time, displayedComponents: .hourAndMinute) {
                            SettingsLabel(title: "Time", symbol: "clock")
                        }
                        .tint(Theme.accent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.row)
                    }
                    daysPicker
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .animation(Motion.step, value: denied)
            }
            .background(Theme.background)
            .navigationTitle("Reminders")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .task {
            load()
            await refreshStatus()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await refreshStatus() }
        }
        .onChange(of: isOn) { _, on in setReminders(on) }
        .onChange(of: time) { _, new in saveTime(new) }
        .onChange(of: days) { _, new in saveDays(new) }
        .sensoryFeedback(.impact(weight: .light), trigger: isOn)
        .sensoryFeedback(.selection, trigger: days)
    }

    private var daysPicker: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Training days")
                .font(Theme.Typeface.column)
                .foregroundStyle(Theme.muted)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(Self.weekOrder, id: \.self) { day in
                    let calendar = DateMath.calendar
                    ReminderDayChip(
                        title: calendar.veryShortStandaloneWeekdaySymbols[day - 1],
                        label: calendar.standaloneWeekdaySymbols[day - 1],
                        isSelected: days.contains(day)
                    ) {
                        if days.contains(day) { days.remove(day) } else { days.insert(day) }
                    }
                }
            }
            Text(days.isEmpty
                 ? "No days picked, so previews come every day. Pick days to match your plan."
                 : "These are your training days. They also set how many sessions your plan counts on.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.opacity)
        }
    }

    private var deniedNote: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Label("Notifications are off", systemImage: "bell.slash.fill")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text("\(AppConfig.name) isn't allowed to send notifications. Turn them on in the Settings app, then come back here.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            SecondaryButton(title: "Open Settings", systemImage: "gearshape") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
        }
        .padding(Theme.Spacing.md)
        .cardBackground()
    }

    private func load() {
        let profile = model.profile
        isOn = model.remindersOn
        days = Set(profile.specificDays)
        time = DateMath.calendar.date(
            bySettingHour: profile.reminderMinutes / 60, minute: profile.reminderMinutes % 60, second: 0, of: .now
        ) ?? .now
    }

    private func refreshStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        denied = settings.authorizationStatus == .denied
    }

    private func setReminders(_ on: Bool) {
        guard on != model.remindersOn else { return }
        guard on else {
            model.remindersOn = false
            Reminders.cancelWorkoutPreviews()
            return
        }
        Task {
            if await Reminders.requestAuthorization() {
                model.remindersOn = true
                await schedule()
            } else {
                isOn = false
                await refreshStatus()
            }
        }
    }

    private func saveTime(_ date: Date) {
        let parts = DateMath.calendar.dateComponents([.hour, .minute], from: date)
        let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        guard minutes != model.profile.reminderMinutes else { return }
        model.setAnswer(String(minutes), for: ProfileKey.reminderMinutes)
        reschedule()
    }

    private func saveDays(_ picked: Set<Int>) {
        let list = picked.sorted()
        guard list != model.profile.specificDays.sorted() else { return }
        model.setAnswer(list.isEmpty ? nil : list.map(String.init).joined(separator: ","), for: ProfileKey.specificDays)
        reschedule()
    }

    private func reschedule() {
        guard model.remindersOn else { return }
        Task { await schedule() }
    }

    private func schedule() async {
        let profile = model.profile
        await Reminders.scheduleWorkoutPreviews(weekdays: profile.specificDays, minutes: profile.reminderMinutes, name: profile.name)
    }
}
