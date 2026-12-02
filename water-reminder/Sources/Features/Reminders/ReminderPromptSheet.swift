import SwiftUI

/// The app's own pre-prompt, shown before the system one: what a reminder looks like, how many come
/// and between which times, then "Allow notifications" (the only button that shows the system
/// prompt) or "Not now". When the person says no, now or earlier, the same sheet says so and offers
/// the Settings app; coming back with notifications allowed turns reminders on and closes it.
struct ReminderPromptSheet: View {
    @State private var mode: ReminderPromptMode

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAsking = false

    init(mode: ReminderPromptMode) {
        _mode = State(initialValue: mode)
    }

    private var title: String {
        switch mode {
        case .ask: ReminderConfig.promptTitle
        case .denied: ReminderConfig.deniedTitle
        }
    }

    private var message: String {
        switch mode {
        case .ask:
            ReminderConfig.promptMessage(count: settings.schedule.countText, window: settings.schedule.windowText)
        case .denied:
            ReminderConfig.deniedMessage
        }
    }

    private var primaryTitle: String {
        switch mode {
        case .ask: "Allow notifications"
        case .denied: "Open Settings"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ReminderPreview(time: ReminderSchedule.hourText(settings.reminderStartHour))

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .id(mode)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: primaryTitle, isLoading: isAsking, action: primary)
                Button("Not now", action: close)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
                    .disabled(isAsking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
        .animation(Motion.step, value: mode)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active, mode == .denied {
                Task { await recheck() }
            }
        }
    }

    private func primary() {
        switch mode {
        case .ask:
            Task { await ask() }
        case .denied:
            if let url = SystemSettings.url {
                openURL(url)
            }
        }
    }

    private func close() {
        dismiss()
    }

    /// Shows the system prompt. A yes turns reminders on and closes the sheet; a no turns the sheet
    /// into the denied state in place.
    private func ask() async {
        isAsking = true
        defer { isAsking = false }
        if await Reminders.requestPermission() {
            settings.remindersEnabled = true
            dismiss()
        } else {
            mode = .denied
        }
    }

    /// Back from the Settings app: if notifications are allowed now, finish the job.
    private func recheck() async {
        guard await Reminders.access() == .allowed else { return }
        settings.remindersEnabled = true
        dismiss()
    }
}
