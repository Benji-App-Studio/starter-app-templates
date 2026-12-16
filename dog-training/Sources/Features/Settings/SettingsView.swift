import StoreKit
import SwiftData
import SwiftUI

/// Settings, pushed from the profile: the training reminder, units, appearance, subscription,
/// about, data, and in debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase

    @State private var reminderOn = false
    @State private var permission: NotificationPermission?
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDeleteData = false
    @State private var confirmsResetApp = false
    @State private var resets = 0
    @State private var loads = 0

    var body: some View {
        @Bindable var model = model
        List {
            Section {
                Toggle(isOn: $reminderOn) {
                    Label("Training reminder", systemImage: "bell")
                }
                if reminderOn {
                    ReminderEditor(reminder: $model.reminder)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            } header: {
                Text("Reminders")
            } footer: {
                if permission == .needsSettings {
                    NotificationsOffNote(onOpenSettings: openSystemSettings)
                }
            }

            Section("Preferences") {
                Picker(selection: $model.usesKilometres) {
                    Text("Kilometres").tag(true)
                    Text("Miles").tag(false)
                } label: {
                    Label("Distance", systemImage: "ruler")
                }
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                } label: {
                    Label("Theme", systemImage: "circle.lefthalf.filled")
                }
            }

            Section("Subscription") {
                LabeledContent {
                    Text(model.entitled ? "PRO" : "Free").foregroundStyle(model.entitled ? Theme.mint : Theme.muted)
                } label: {
                    Label("Status", systemImage: "checkmark.seal")
                }
                if !model.entitled {
                    Button { model.presentPaywall() } label: {
                        Label("Upgrade to PRO", systemImage: "sparkles")
                    }
                }
                Button { Task { notice = await store.restore() } } label: {
                    Label(store.isRestoring ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                }
                .disabled(store.isWorking)
                Button { showsManage = true } label: {
                    Label("Manage subscription", systemImage: "creditcard")
                }
            }

            Section("About") {
                Button { openURL(AppConfig.termsURL) } label: { Label("Terms of use", systemImage: "doc.text") }
                Button { openURL(AppConfig.privacyURL) } label: { Label("Privacy policy", systemImage: "hand.raised") }
                Button { requestReview() } label: { Label("Rate the app", systemImage: "star") }
                Button { if let url = AppConfig.contactURL { openURL(url) } } label: { Label("Contact us", systemImage: "envelope") }
                LabeledContent {
                    Text("\(AppConfig.version) (\(AppConfig.build))").monospacedDigit()
                } label: {
                    Label("Version", systemImage: "info.circle")
                }
            }

            Section("Data") {
                Button(role: .destructive) { confirmsDeleteData = true } label: {
                    Label("Delete all data", systemImage: "trash")
                }
                .labelStyle(.badge(tint: Theme.danger))
                .confirmationDialog("Delete all data?", isPresented: $confirmsDeleteData, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: deleteData)
                } message: {
                    Text("Deletes lesson progress, training sessions, walks, events, health checks and moments, and turns reminders off. This cannot be undone.")
                }
            }

            #if DEBUG
            Section("Development") {
                Button {
                    SampleData.load(into: context, model: model)
                    loads += 1
                } label: {
                    Label("Load sample data", systemImage: "chart.bar")
                }
                Button(role: .destructive) { confirmsResetApp = true } label: {
                    Label("Reset app", systemImage: "arrow.counterclockwise")
                }
                .labelStyle(.badge(tint: Theme.danger))
                .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                    Button("Reset", role: .destructive, action: resetApp)
                } message: {
                    Text("Clears onboarding, the dog's profile and the mock subscription. Records stay.")
                }
            }
            #endif
        }
        .font(Theme.Typeface.body)
        .labelStyle(.badge)
        .listSectionSpacing(Theme.Spacing.lg)
        .tint(Theme.accent)
        .foregroundStyle(Theme.ink)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: resets)
        .sensoryFeedback(.success, trigger: loads)
        .sensoryFeedback(.selection, trigger: reminderOn)
        .onAppear { reminderOn = model.reminder.isOn }
        .task { permission = await Reminders.currentPermission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { permission = await Reminders.currentPermission() } }
        }
        .onChange(of: reminderOn) { _, on in applyReminder(on) }
        .onChange(of: model.reminder) { _, reminder in
            Task { await Reminders.applyTraining(reminder, dogName: model.dog.name) }
        }
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    private func applyReminder(_ on: Bool) {
        guard on != model.reminder.isOn else { return }
        guard on else {
            model.reminder.isOn = false
            return
        }
        Task {
            let result = await Reminders.requestPermission()
            permission = result == .denied ? .needsSettings : result
            if result == .granted {
                model.reminder.isOn = true
            } else {
                reminderOn = false
            }
        }
    }

    private func deleteData() {
        DataReset.deleteAll(in: context)
        model.favorites = []
        model.passportIssued = nil
        model.reminder.isOn = false
        reminderOn = false
        Reminders.cancelAll()
        resets += 1
    }

    private func resetApp() {
        store.resetMock()
        Reminders.cancelAll()
        model.reset()
    }
}
