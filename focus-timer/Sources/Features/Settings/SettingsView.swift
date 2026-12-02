import StoreKit
import SwiftData
import SwiftUI
import UIKit

/// Focus preferences first, then the rows every template keeps: Theme, Status, Restore, Manage
/// subscription, Terms, Privacy, Rate, Contact, Version. Then Delete all sessions, and in debug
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
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $preferences.focusMinutes, in: FocusSettings.focusRange, step: FocusSettings.focusStep) {
                        SettingsValueRow(title: "Focus length", detail: "Where the dial starts", value: "\(preferences.focusMinutes) min")
                    }
                    Stepper(value: $preferences.breakMinutes, in: FocusSettings.breakRange, step: FocusSettings.breakStep) {
                        SettingsValueRow(title: "Break length", value: "\(preferences.breakMinutes) min")
                    }
                    Stepper(value: $preferences.dailyGoal, in: FocusSettings.goalRange) {
                        SettingsValueRow(title: "Daily goal", detail: "Sessions that make a full day", value: "\(preferences.dailyGoal)")
                    }
                    Toggle(isOn: $preferences.alerts) {
                        SettingsValueRow(title: "Alert when the dial runs out", detail: "At the end of each session and break")
                    }
                } header: {
                    Text("Focus")
                } footer: {
                    if permission == .needsSettings {
                        AlertsOffNote(onOpenSettings: openSystemSettings)
                    }
                }
                .listRowBackground(Theme.raised)

                Section("Appearance") {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                }
                .listRowBackground(Theme.raised)

                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Active" : "Not subscribed")
                    Button(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise", action: restore)
                        .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                }
                .listRowBackground(Theme.raised)

                Section("About") {
                    Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                    Button("Rate the app", systemImage: "star") { requestReview() }
                    Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }
                .listRowBackground(Theme.raised)

                Section("Data") {
                    Button("Delete all sessions", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                        .foregroundStyle(Theme.destructive)
                        .confirmationDialog("Delete all sessions?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                            Button("Delete", role: .destructive, action: deleteAllSessions)
                        } message: {
                            Text("Your history, totals and streak start from zero. This cannot be undone.")
                        }
                }
                .listRowBackground(Theme.raised)

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "tray.and.arrow.down", action: loadSampleData)
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) { confirmsReset = true }
                        .foregroundStyle(Theme.destructive)
                        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                            Button("Reset", role: .destructive, action: resetApp)
                        } message: {
                            Text("Clears onboarding, the mock subscription and your focus settings. Sessions are kept.")
                        }
                }
                .listRowBackground(Theme.raised)
                #endif
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .foregroundStyle(Theme.ink)
            .navigationTitle("Settings")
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
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.termsURL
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
