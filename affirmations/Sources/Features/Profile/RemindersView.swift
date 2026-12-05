import SwiftUI

/// Reminders after onboarding: the switch, a sample, and the same schedule form.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var isOn = false
    @State private var permission: NotificationPermission?
    @State private var queued = 0

    private var plan: ReminderPlan { settings.state.reminders }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Toggle("Daily reminders", isOn: $isOn)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .tint(Theme.success)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.optionRow)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))

                if permission == .needsSettings || permission == .denied {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Label("Notifications are off for \(AppConfig.name)", systemImage: "bell.slash")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text("Turn them on in the Settings app, then switch reminders on here.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .frame(minHeight: Theme.Size.tapTarget)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .transition(.opacity)
                }

                NotificationPreview(text: AffirmationLibrary.line(id: "growth-001")?.text ?? "I can do the next small thing.")
                ReminderForm()
                    .opacity(isOn ? 1 : 0.5)
                    .disabled(!isOn)

                Text(isOn
                     ? "\(plan.count) a day from the topic you are reading. \(queued) are queued; the queue is topped up each time you open the app."
                     : "Switch reminders on to get a line from your topic through the day.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .animation(Motion.quick, value: permission)
        .animation(Motion.quick, value: isOn)
        .sensoryFeedback(.impact(weight: .light), trigger: isOn)
        .onAppear { isOn = plan.isOn }
        .task { await refresh() }
        .onChange(of: isOn) { _, on in apply(on) }
        .onChange(of: plan) { _, _ in Task { await countQueued() } }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await refresh() } }
        }
    }

    private func apply(_ on: Bool) {
        guard on != plan.isOn else { return }
        guard on else {
            settings.state.reminders.isOn = false
            return
        }
        Task {
            let result = await Reminders.requestPermission()
            permission = result
            if result == .granted {
                settings.state.reminders.isOn = true
            } else {
                isOn = false
            }
        }
    }

    private func refresh() async {
        permission = await Reminders.currentPermission()
        // Permission taken away in the Settings app switches reminders off here too.
        if permission != .granted && plan.isOn {
            settings.state.reminders.isOn = false
            isOn = false
        }
        await countQueued()
    }

    private func countQueued() async {
        // The feed reschedules on every change; give it a moment before counting.
        try? await Task.sleep(for: .milliseconds(700))
        queued = await Reminders.pendingCount()
    }
}
