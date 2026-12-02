import SwiftData
import SwiftUI

/// Settings on the night sky, not a grouped form: the plan drawn as a 24-hour dial first, then
/// reminders and the rows every template keeps: Theme, Status, Restore, Manage subscription, Terms,
/// Privacy, Rate, Contact, Version, Reset data, and in debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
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

    private var subtitle: String {
        let start = FastCalendar.time(hour: preferences.startHour, minute: preferences.startMinute)
        return "\(preferences.plan.id) plan, fasting from \(FastFormat.time(start))"
    }

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    SheetTitle(title: "Settings", subtitle: subtitle)
                        .padding(.horizontal, Theme.Spacing.gutter)

                    SettingsPlanSection()

                    Group {
                        SettingsSection(title: "Reminders") {
                            Toggle(isOn: $goalAlert) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    SettingsIcon(symbol: "bell")
                                    SettingsLabel(title: "Alert when the fast ends", detail: "The moment the ring reaches its goal")
                                }
                            }
                            .settingsRow()
                            Toggle(isOn: $startReminder) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    SettingsIcon(symbol: "moon")
                                    SettingsLabel(title: "Daily start reminder", detail: "When your last meal is usually over")
                                }
                            }
                            .settingsRow()
                        } footer: {
                            if permission == .needsSettings {
                                NotificationsOffNote(onOpenSettings: openSystemSettings)
                            }
                        }

                        SettingsSection(title: "Appearance") {
                            HStack(spacing: Theme.Spacing.sm) {
                                SettingsIcon(symbol: "circle.lefthalf.filled")
                                Text("Theme")
                                    .font(Theme.Typeface.body)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Picker("Theme", selection: $model.appearance) {
                                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                                }
                                .pickerStyle(.menu)
                                .labelsHidden()
                            }
                            .settingsRow()
                        }

                        SettingsSubscriptionSection(notice: $notice, showsManage: $showsManage)

                        SettingsAboutSection()

                        SettingsSection(title: "Data") {
                            SettingsButton(title: "Reset data", symbol: "trash", isDestructive: true, action: askResetData)
                                .confirmationDialog("Reset data?", isPresented: $confirmsResetData, titleVisibility: .visible) {
                                    Button("Reset", role: .destructive, action: resetData)
                                } message: {
                                    Text("Deletes every fast, your plan and reminders. This cannot be undone.")
                                }
                        }

                        #if DEBUG
                        SettingsSection(title: "Development") {
                            SettingsButton(title: "Load sample data", symbol: "chart.bar", action: loadSampleData)
                            SettingsButton(title: "Reset app", symbol: "arrow.counterclockwise", isDestructive: true, action: askResetApp)
                                .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                                    Button("Reset", role: .destructive, action: resetApp)
                                } message: {
                                    Text("Clears onboarding and the mock subscription. Your fasts stay.")
                                }
                        }
                        #endif
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            // A solid edge under the Done button, so rows never scroll beneath it.
            .scrollEdgeEffectStyle(.hard, for: .top)
            .tint(Theme.accent)
            .foregroundStyle(Theme.ink)
            .background(NightSky())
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

    private func askResetData() {
        confirmsResetData = true
    }

    private func resetData() {
        FastActions.resetAll(context: context, preferences: preferences)
        syncToggles()
    }

    private func loadSampleData() {
        SampleData.load(into: context, startHour: preferences.startHour)
    }

    private func askResetApp() {
        confirmsResetApp = true
    }

    private func resetApp() {
        store.resetMock()
        model.reset()
        dismiss()
    }
}
