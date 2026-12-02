import SwiftUI

/// The app's own pre-prompt, shown before the system one: the reminder as it will arrive, when it
/// comes, and "Allow notifications" (the only button that shows the system prompt) or "Not now".
/// When notifications were refused, now or earlier, it says so in place and offers iOS Settings;
/// coming back with them allowed turns the reminder on. Used as a sheet from the Settings switch and
/// in place inside the reminder time sheet.
struct ReminderPermissionView: View {
    let hour: Int
    /// Called once: true when the reminder ended up on.
    let onFinish: (Bool) -> Void

    @Environment(ReminderStore.self) private var reminders
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var mode: ReminderPermissionMode
    @State private var isWorking = false
    @State private var failed = false

    init(hour: Int, mode: ReminderPermissionMode, onFinish: @escaping (Bool) -> Void) {
        self.hour = hour
        self.onFinish = onFinish
        _mode = State(initialValue: mode)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ReminderPreview(hour: hour)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if failed {
                        Label("iOS did not take the reminder. Try again in a moment.", systemImage: "exclamationmark.circle")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .padding(.top, Theme.Spacing.xxs)
                            .transition(.opacity)
                    }
                }
                .id(mode)
                .transition(Motion.promptTransition(reduceMotion: reduceMotion))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.paper)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: primaryTitle, isLoading: isWorking, action: primary)
                Button("Not now") { onFinish(false) }
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
                    .disabled(isWorking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.paper)
        }
        .animation(Motion.step, value: mode)
        .animation(Motion.quick, value: failed)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active, mode == .denied {
                Task { await recheck() }
            }
        }
    }

    private var title: String {
        switch mode {
        case .ask, .confirm: "A nudge at \(DayKey.hour(hour))"
        case .denied: "Notifications are off"
        }
    }

    private var message: String {
        switch mode {
        case .ask, .confirm:
            "One notification a day, at the hour you picked, asking how the day went. Nothing else is sent. You can turn it off in Settings any time."
        case .denied:
            "\(AppConfig.name) is not allowed to send notifications, so the reminder cannot reach you. In iOS Settings, open Notifications and turn on Allow Notifications, then come back here."
        }
    }

    private var primaryTitle: String {
        switch mode {
        case .ask: "Allow notifications"
        case .confirm: "Turn on reminder"
        case .denied: "Open Settings"
        }
    }

    private func primary() {
        switch mode {
        case .ask:
            Task { await ask() }
        case .confirm:
            Task { await turnOn() }
        case .denied:
            if let url = URL(string: UIApplication.openSettingsURLString) {
                openURL(url)
            }
        }
    }

    /// Shows the system prompt. A yes schedules the reminder; a no turns this into the denied state.
    private func ask() async {
        isWorking = true
        defer { isWorking = false }
        if await reminders.requestAccess() {
            await turnOn()
        } else {
            mode = .denied
        }
    }

    private func turnOn() async {
        isWorking = true
        defer { isWorking = false }
        failed = false
        if await reminders.turnOn(hour: hour) {
            onFinish(true)
        } else {
            failed = true
        }
    }

    /// Back from iOS Settings: if notifications are allowed now, finish the job.
    private func recheck() async {
        await reminders.refreshAccess()
        guard reminders.access == .allowed else { return }
        await turnOn()
    }
}
