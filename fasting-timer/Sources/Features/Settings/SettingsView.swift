import StoreKit
import SwiftData
import SwiftUI

/// Plan, reminders and start time first, then the rows every template keeps: Theme, Status,
/// Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version, and Reset app in debug.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Query(filter: #Predicate<Fast> { $0.endedAt == nil }) private var running: [Fast]

    @State private var goalAlert = false
    @State private var startReminder = false
    @State private var prompt: ReminderKind?
    @State private var permission: NotificationPermission?
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsResetData = false
    @State private var confirmsResetApp = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section("Fasting plan") {
                    ProtocolPicker(selection: preferences.protocolID, inset: 0, onSelect: selectPlan)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section {
                    Toggle(isOn: $goalAlert) {
                        SettingsLabel(title: "Alert when the fast ends", detail: "The moment the ring reaches its goal")
                    }
                    Toggle(isOn: $startReminder) {
                        SettingsLabel(title: "Daily start reminder", detail: "When your last meal is usually over")
                    }
                    StartTimeControl()
                } header: {
                    Text("Reminders")
                } footer: {
                    if permission == .needsSettings {
                        NotificationsOffNote(onOpenSettings: openSystemSettings)
                    }
                }
                .listRowBackground(Theme.surface)

                Section("Appearance") {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                }
                .listRowBackground(Theme.surface)

                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Active" : "Not subscribed")
                    Button(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise", action: restore)
                        .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                }
                .listRowBackground(Theme.surface)

                Section("About") {
                    Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                    Button("Rate the app", systemImage: "star") { requestReview() }
                    Button("Contact us", systemImage: "envelope", action: contact)
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }
                .listRowBackground(Theme.surface)

                Section("Data") {
                    Button("Reset data", systemImage: "trash", role: .destructive) { confirmsResetData = true }
                        .confirmationDialog("Reset data?", isPresented: $confirmsResetData, titleVisibility: .visible) {
                            Button("Reset", role: .destructive, action: resetData)
                        } message: {
                            Text("Deletes every fast, your plan and reminders. This cannot be undone.")
                        }
                }
                .listRowBackground(Theme.surface)

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "chart.bar", action: loadSampleData)
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) { confirmsResetApp = true }
                        .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                            Button("Reset", role: .destructive, action: resetApp)
                        } message: {
                            Text("Clears onboarding and the mock subscription. Your fasts stay.")
                        }
                }
                .listRowBackground(Theme.surface)
                #endif
            }
            .textCase(nil)
            .scrollContentBackground(.hidden)
            .background(NightSky())
            .foregroundStyle(Theme.ink)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .sheet(item: $prompt, onDismiss: promptClosed) { kind in
                NotificationPrompt(kind: kind)
            }
        }
        .onAppear(perform: syncToggles)
        .task { await readPermission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await readPermission() } }
        }
        .onChange(of: goalAlert) { _, on in applyGoalAlert(on) }
        .onChange(of: startReminder) { _, on in applyStartReminder(on) }
    }

    private func contact() {
        if let url = AppConfig.contactURL { openURL(url) }
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    private func readPermission() async {
        permission = await Reminders.currentPermission()
    }

    /// The pre-prompt may have switched a reminder on; show what now applies.
    private func promptClosed() {
        syncToggles()
        Task { await readPermission() }
    }

    private func syncToggles() {
        goalAlert = preferences.endAlert
        startReminder = preferences.startReminder
    }

    private func selectPlan(_ plan: FastingProtocol) {
        // Settings sets the plan for the next fast; the timer's chips also move a running one.
        preferences.protocolID = plan.id
    }

    private func applyGoalAlert(_ on: Bool) {
        guard on != preferences.endAlert else { return }
        Task {
            let applied = await FastActions.setGoalAlert(on, active: running.first, preferences: preferences)
            if applied != on {
                // Needs permission first: the switch stays off and the pre-prompt explains.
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

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func resetData() {
        FastActions.resetAll(context: context, preferences: preferences)
        syncToggles()
    }

    private func loadSampleData() {
        SampleData.load(into: context, startHour: preferences.startHour)
    }

    private func resetApp() {
        store.resetMock()
        model.reset()
        dismiss()
    }
}
