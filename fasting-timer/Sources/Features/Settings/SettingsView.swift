import StoreKit
import SwiftData
import SwiftUI

/// Settings, pushed from Profile: account details, reminders, appearance, subscription, about,
/// data, and in debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @Query(filter: #Predicate<Fast> { $0.endedAt == nil }) private var running: [Fast]

    @State private var goalAlert = false
    @State private var startReminder = false
    @State private var prompt: ReminderKind?
    @State private var permission: NotificationPermission?
    @State private var showsManage = false
    @State private var showsCode = false
    @State private var notice: Notice?
    @State private var confirmsResetData = false
    @State private var confirmsResetApp = false
    @State private var resets = 0

    var body: some View {
        @Bindable var model = model
        List {
            Section("Account") {
                NavigationLink {
                    EditProfileView()
                } label: {
                    Label("Account details", systemImage: "person.crop.circle")
                }
            }

            Section {
                Toggle(isOn: $goalAlert) {
                    Label("Alert when the fast ends", systemImage: "bell")
                }
                Toggle(isOn: $startReminder) {
                    Label("Daily start reminder", systemImage: "clock")
                }
            } header: {
                Text("Reminders")
            } footer: {
                if permission == .needsSettings {
                    NotificationsOffNote(onOpenSettings: openSystemSettings)
                }
            }

            Section("Appearance") {
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                } label: {
                    Label("Theme", systemImage: "circle.lefthalf.filled")
                }
            }

            Section("Subscription") {
                LabeledContent {
                    Text(model.entitled ? "PRO" : "Free").foregroundStyle(model.entitled ? Theme.success : Theme.muted)
                } label: {
                    Label("Status", systemImage: "checkmark.seal")
                }
                if !model.entitled {
                    Button { model.presentPaywall(.plans) } label: {
                        Label("Upgrade to PRO", systemImage: "sparkles")
                    }
                }
                Button { Task { notice = await store.restore() } } label: {
                    Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                }
                .disabled(store.isWorking)
                Button { showsCode = true } label: {
                    Label("Redeem an invite code", systemImage: "ticket")
                }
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
                Button(role: .destructive) { confirmsResetData = true } label: {
                    Label("Delete all data", systemImage: "trash")
                }
                .confirmationDialog("Delete all data?", isPresented: $confirmsResetData, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: resetData)
                } message: {
                    Text("Deletes every fast, weigh-in, meal and daily log, plus your plan and reminders. This cannot be undone.")
                }
            }

            #if DEBUG
            Section("Development") {
                Button { SampleData.load(into: context, startHour: preferences.startHour, profile: model.profile) } label: {
                    Label("Load sample data", systemImage: "chart.bar")
                }
                Button(role: .destructive) { confirmsResetApp = true } label: {
                    Label("Reset app", systemImage: "arrow.counterclockwise")
                }
                .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                    Button("Reset", role: .destructive, action: resetApp)
                } message: {
                    Text("Clears onboarding and the mock subscription. Your data stays.")
                }
            }
            #endif
        }
        .font(Theme.Typeface.body)
        .tint(Theme.accent)
        .foregroundStyle(Theme.ink)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: resets)
        .sheet(isPresented: $showsCode) {
            CodeEntrySheet { code in
                model.redeemedCode = code
                model.presentPaywall(.plans)
            }
        }
        .sheet(item: $prompt, onDismiss: promptClosed) { kind in
            NotificationPrompt(kind: kind)
        }
        .onAppear(perform: syncToggles)
        .task { await readPermission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await readPermission() } }
        }
        .onChange(of: goalAlert) { _, on in applyGoalAlert(on) }
        .onChange(of: startReminder) { _, on in applyStartReminder(on) }
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    private func readPermission() async {
        permission = await Reminders.currentPermission()
    }

    private func promptClosed() {
        syncToggles()
        Task { await readPermission() }
    }

    private func syncToggles() {
        goalAlert = preferences.endAlert
        startReminder = preferences.startReminder
    }

    private func applyGoalAlert(_ on: Bool) {
        guard on != preferences.endAlert else { return }
        Task {
            let applied = await FastActions.setGoalAlert(on, active: running.first, preferences: preferences)
            if applied != on {
                goalAlert = false
                prompt = .goalAlert
            }
        }
    }

    private func applyStartReminder(_ on: Bool) {
        guard on != preferences.startReminder else { return }
        Task {
            let applied = await FastActions.setStartReminder(on, preferences: preferences)
            if applied != on {
                startReminder = false
                prompt = .startReminder
            }
        }
    }

    private func resetData() {
        FastActions.resetAll(context: context, preferences: preferences)
        syncToggles()
        resets += 1
    }

    private func resetApp() {
        store.resetMock()
        model.reset()
    }
}
