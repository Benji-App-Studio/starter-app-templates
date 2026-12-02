import SwiftUI
import UIKit

/// The app's own ask before iOS asks: what the alerts are and when they come, then "Allow
/// notifications" (which shows the system prompt) or "Not now". If notifications were turned off
/// before, iOS will not ask again, so it says so and offers Settings instead.
/// Turning alerts on here sets `FocusPreferences.alerts`; any way out marks the offer as made.
struct AlertsPrompt: View {
    @Environment(FocusPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    /// Nil until read, so the button never offers the wrong thing for a frame.
    @State private var permission: AlertPermission?
    @State private var isAsking = false

    private var isOff: Bool { permission == .needsSettings }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                AlertsPromptDial(minutes: preferences.focusMinutes)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(isOff ? AlertsConfig.offTitle : AlertsConfig.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.opacity)
                    Text(isOff ? AlertsConfig.offBody : AlertsConfig.body)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.opacity)
                }
                .accessibilityElement(children: .combine)

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(AlertsConfig.lines) { line in
                        PlanLine(symbol: line.symbol, text: line.text)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(
                    title: isOff ? AlertsConfig.openSettings : AlertsConfig.allow,
                    systemImage: isOff ? "gearshape" : "bell",
                    isLoading: isAsking,
                    isEnabled: permission != nil,
                    action: primary
                )
                QuietButton(title: AlertsConfig.notNow) { dismiss() }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
        .animation(Motion.step, value: isOff)
        .task { await refresh() }
        .onAppear { preferences.alertsOffered = true }
        .onChange(of: scenePhase) { _, phase in
            // Back from iOS Settings: if notifications are on now, so are the alerts. The system
            // prompt itself also flips the scene phase, so ignore it while that prompt is up.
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
        let result = await SessionAlerts.requestPermission()
        permission = result
        if result == .granted {
            preferences.alerts = true
        }
        // Declined in the system prompt: that was the answer, so the sheet goes; Settings explains
        // how to turn alerts on later.
        if result == .granted || result == .denied {
            dismiss()
        }
    }

    private func refresh() async {
        let current = await SessionAlerts.currentPermission()
        if current == .granted, permission == .needsSettings {
            preferences.alerts = true
            dismiss()
        }
        permission = current
    }
}
