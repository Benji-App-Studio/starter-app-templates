import SwiftData
import SwiftUI

/// The training reminder: which weekdays, what time, and Save. Saving asks for notification
/// permission the first time; if notifications are off for the app, it says so and offers Settings.
struct ReminderSettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var isOn = true
    @State private var days: Set<Int> = []
    @State private var time = Date.now
    @State private var permission: NotificationPermission?
    @State private var isSaving = false
    @State private var saves = 0
    @State private var earned = 0

    private let calendar = Calendar.current

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Toggle(isOn: $isOn) {
                    Label("Training reminder", systemImage: "bell")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                }
                .tint(Theme.accent)
                .card()
                VStack(spacing: Theme.Spacing.lg) {
                    HStack(spacing: Theme.Spacing.xxs) {
                        ForEach(1...7, id: \.self) { day in
                            DayToggle(title: calendar.shortWeekdaySymbols[day - 1], isSelected: days.contains(day)) {
                                if days.contains(day) { days.remove(day) } else { days.insert(day) }
                            }
                        }
                    }
                    Text("Set your exercise time")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                    DatePicker("Exercise time", selection: $time, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                    Text(RemindersConfig.encouragement)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                }
                .opacity(isOn ? 1 : Theme.disabledOpacity)
                .disabled(!isOn)
                .animation(Motion.quick, value: isOn)
                if permission == .denied {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Label(RemindersConfig.offNote, systemImage: "bell.slash")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                        LinkButton(title: "Open Settings", color: Theme.accent) {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                    }
                    .card()
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Save", isLoading: isSaving, isEnabled: !isOn || !days.isEmpty, action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .navigationTitle("Training Reminder")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(.selection, trigger: days)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear(perform: load)
        .task { permission = await Reminders.currentPermission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { permission = await Reminders.currentPermission() } }
        }
    }

    private func load() {
        isOn = model.reminderOn || !hasSavedBefore
        days = model.reminderDays
        time = calendar.date(bySettingHour: model.reminderMinutes / 60, minute: model.reminderMinutes % 60, second: 0, of: .now) ?? .now
    }

    /// The switch starts on the first time, because opening this screen means wanting a reminder.
    private var hasSavedBefore: Bool { model.reminderOn }

    private func save() {
        isSaving = true
        Task {
            defer { isSaving = false }
            let parts = calendar.dateComponents([.hour, .minute], from: time)
            let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            guard isOn else {
                Reminders.cancel()
                model.reminderOn = false
                dismiss()
                return
            }
            let result = await Reminders.requestPermission()
            permission = result
            guard result == .granted else { return }
            model.reminderDays = days
            model.reminderMinutes = minutes
            model.reminderOn = true
            await Reminders.schedule(days: days, minutes: minutes)
            earned = Journal.award(.reminder, in: context)
            saves += 1
            dismiss()
        }
    }
}
