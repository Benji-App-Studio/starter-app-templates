import StoreKit
import SwiftData
import SwiftUI
import UIKit

/// Settings printed on the paper like History: an Unbounded title, the plan card (your dial, its
/// break and daily goal, each with minus and plus), then ruled rows: alerts, theme, status, restore,
/// manage subscription, terms, privacy, rate, contact, version, Delete all sessions, and in debug
/// builds sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(FocusPreferences.self) private var preferences
    @Environment(FocusTimer.self) private var timer
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsManage = false
    /// Read on appear and on return to the app, so the note under the alerts switch stays true.
    @State private var permission: AlertPermission?
    @State private var offersAlerts = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        @Bindable var preferences = preferences
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                ScreenTitle(title: "Settings")

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Your dial")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    PlanCard(preferences: preferences)
                }

                SettingsGroup(title: "Alerts") {
                    Toggle(isOn: $preferences.alerts) {
                        SettingsValueRow(title: "Alert when the dial runs out", detail: "At the end of each session and break")
                    }
                    .frame(minHeight: Theme.Size.row)
                    .padding(.vertical, Theme.Spacing.xxs)
                } note: {
                    if permission == .needsSettings {
                        AlertsOffNote(onOpenSettings: openSystemSettings)
                    }
                }

                SettingsGroup(title: "Appearance") {
                    AppearanceChips(appearance: $model.appearance)
                }

                SettingsGroup(title: "Subscription") {
                    SettingsRow(title: "Status", systemImage: "checkmark.seal", value: model.entitled ? "Active" : "Not subscribed")
                    Button(action: restore) {
                        SettingsRow(title: store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    .opacity(store.isWorking ? Theme.Opacity.disabled : 1)
                    Button(action: manage) {
                        SettingsRow(title: "Manage subscription", systemImage: "creditcard", trailingSymbol: "chevron.right")
                    }
                }

                SettingsGroup(title: "About") {
                    Button(action: openTerms) {
                        SettingsRow(title: "Terms of use", systemImage: "doc.text", trailingSymbol: "arrow.up.right")
                    }
                    Button(action: openPrivacy) {
                        SettingsRow(title: "Privacy policy", systemImage: "hand.raised", trailingSymbol: "arrow.up.right")
                    }
                    Button(action: rate) {
                        SettingsRow(title: "Rate the app", systemImage: "star")
                    }
                    Button(action: contact) {
                        SettingsRow(title: "Contact us", systemImage: "envelope", trailingSymbol: "arrow.up.right")
                    }
                    SettingsRow(title: "Version", systemImage: "info.circle", value: "\(AppConfig.version) (\(AppConfig.build))")
                }

                SettingsGroup(title: "Data") {
                    Button(action: askToDelete) {
                        SettingsRow(title: "Delete all sessions", systemImage: "trash", tint: Theme.destructive)
                    }
                    .confirmationDialog("Delete all sessions?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete", role: .destructive, action: deleteAllSessions)
                    } message: {
                        Text("Your history, totals and streak start from zero. This cannot be undone.")
                    }
                }

                #if DEBUG
                SettingsGroup(title: "Development") {
                    Button(action: loadSampleData) {
                        SettingsRow(title: "Load sample data", systemImage: "tray.and.arrow.down")
                    }
                    Button(action: askToReset) {
                        SettingsRow(title: "Reset app", systemImage: "arrow.counterclockwise", tint: Theme.destructive)
                    }
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: resetApp)
                    } message: {
                        Text("Clears onboarding, the mock subscription and your focus settings. Sessions are kept.")
                    }
                }
                #endif
            }
            .buttonStyle(PressStyle())
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: preferences.focusMinutes)
        .sensoryFeedback(.selection, trigger: preferences.breakMinutes)
        .sensoryFeedback(.selection, trigger: preferences.dailyGoal)
        .onChange(of: preferences.alerts) { _, isOn in
            if isOn { Task { await confirmAlerts() } }
        }
        .sheet(isPresented: $offersAlerts, onDismiss: refreshAlerts) {
            AlertsPrompt()
        }
        .task(id: scenePhase) {
            if scenePhase == .active { await recheckAlerts() }
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.termsURL
    }

    private func manage() {
        showsManage = true
    }

    private func openTerms() {
        openURL(AppConfig.termsURL)
    }

    private func openPrivacy() {
        openURL(AppConfig.privacyURL)
    }

    private func rate() {
        requestReview()
    }

    private func contact() {
        openURL(contactURL)
    }

    private func askToDelete() {
        confirmsDelete = true
    }

    private func askToReset() {
        confirmsReset = true
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    /// The switch only stays on with permission. Without it, the switch goes back off and the app's
    /// own pre-prompt explains the alerts before iOS asks (or points to Settings if iOS will not).
    private func confirmAlerts() async {
        let current = await SessionAlerts.currentPermission()
        permission = current
        guard current != .granted else { return }
        preferences.alerts = false
        offersAlerts = true
    }

    private func refreshAlerts() {
        Task { await recheckAlerts() }
    }

    /// Permission can be revoked in iOS Settings; show the switch off in that case.
    private func recheckAlerts() async {
        let current = await SessionAlerts.currentPermission()
        permission = current
        if preferences.alerts, current != .granted {
            preferences.alerts = false
        }
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    private func deleteAllSessions() {
        timer.stop()
        do {
            try context.delete(model: FocusSession.self)
            try context.save()
        } catch {
            context.rollback()
            notice = Notice(
                title: "Sessions not deleted",
                message: "Your iPhone could not update your history, so nothing was removed. Try again in a moment."
            )
        }
    }

    private func loadSampleData() {
        SampleData.insert(into: context, focusMinutes: preferences.focusMinutes)
        notice = Notice(title: "Sample data added", message: "Two weeks of sessions are in your history.")
    }

    private func resetApp() {
        timer.stop()
        preferences.reset()
        store.resetMock()
        model.reset()
    }
}
