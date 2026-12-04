import SwiftData
import SwiftUI
import UIKit

/// The app's own ask before iOS asks: what it will send and when, then "Allow notifications"
/// (the only place the system prompt is shown) or "Not now". If notifications were turned off
/// before, iOS will not ask again, so it says so and offers Settings instead. On permission it
/// switches on the reminder it was opened for.
struct NotificationPrompt: View {
    let kind: ReminderKind

    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Query(filter: #Predicate<Fast> { $0.endedAt == nil }) private var running: [Fast]
    /// Nil until read, so the button never offers the wrong thing for a frame.
    @State private var permission: NotificationPermission?
    @State private var isAsking = false
    @State private var turnedOn = 0

    private var isOff: Bool { permission == .needsSettings }
    private var startTime: String {
        FastFormat.time(FastCalendar.time(hour: preferences.startHour, minute: preferences.startMinute))
    }

    private var title: String {
        if isOff { return NotificationsConfig.offTitle }
        return kind == .goalAlert ? NotificationsConfig.goalTitle : NotificationsConfig.startTitle
    }

    private var message: String {
        if isOff { return NotificationsConfig.offBody }
        return kind == .goalAlert
            ? NotificationsConfig.goalBody(hours: running.first?.goalHours ?? preferences.plan.fastHours)
            : NotificationsConfig.startBody(time: startTime)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Mascot(pose: .bell, size: Theme.Size.stepArt)
                    .frame(maxWidth: .infinity)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(message)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .contentTransition(.opacity)
                .accessibilityElement(children: .combine)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(NotificationsConfig.lines) { line in
                        Label(line.text.replacing("{time}", with: startTime), systemImage: line.symbol)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                    }
                }
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(
                    title: isOff ? NotificationsConfig.openSettings : NotificationsConfig.allow,
                    isLoading: isAsking,
                    isEnabled: permission != nil,
                    action: primary
                )
                LinkButton(title: NotificationsConfig.notNow) { dismiss() }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
            .background(Theme.background)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .animation(Motion.screen, value: isOff)
        .sensoryFeedback(.success, trigger: turnedOn)
        .task { await refresh() }
        .onChange(of: scenePhase) { _, phase in
            // Back from iOS Settings: if notifications are on now, so is the reminder. The system
            // prompt itself also changes the scene phase, so ignore it while that prompt is up.
            if phase == .active && !isAsking { Task { await refresh() } }
        }
    }

    private func primary() {
        if isOff {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        } else {
            Task { await ask() }
        }
    }

    private func ask() async {
        isAsking = true
        defer { isAsking = false }
        let result = await Reminders.requestPermission()
        permission = result
        switch result {
        case .granted: await turnOn()
        case .denied: dismiss()
        case .needsSettings, .notAsked: break
        }
    }

    private func refresh() async {
        let current = await Reminders.currentPermission()
        if current == .granted, permission == .needsSettings {
            permission = current
            await turnOn()
            return
        }
        permission = current
    }

    private func turnOn() async {
        await FastActions.turnOn(kind, active: running.first, preferences: preferences)
        turnedOn += 1
        dismiss()
    }
}
