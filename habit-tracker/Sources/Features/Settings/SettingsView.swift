import StoreKit
import SwiftData
import SwiftUI

/// Habits (reminders, check-in time), then the rows every template keeps: Theme, Status, Restore,
/// Manage subscription, Terms, Privacy, Rate, Contact, Version; Delete all habits; and in debug
/// builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Query private var habits: [Habit]
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var showsPermissionDenied = false
    @State private var confirmsDeleteAll = false
    @State private var confirmsSample = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section {
                    ScreenHeader(title: "Settings")
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section {
                    Toggle(isOn: $model.remindersEnabled) {
                        SettingsLabel(
                            title: "Reminders",
                            detail: model.remindersEnabled ? "At each habit's time, on its days" : "Off",
                            symbol: "bell.fill"
                        )
                    }
                    Picker(selection: $model.checkinID) {
                        ForEach(HabitStarters.checkinTimes) { time in
                            Text("\(time.label), \(time.formatted)").tag(time.id)
                        }
                    } label: {
                        SettingsLabel(title: "Check-in time", detail: "Default reminder for new habits", symbol: "clock")
                    }
                    .pickerStyle(.menu)
                } header: {
                    Text("Habits")
                }

                Section("Appearance") {
                    Picker(selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    } label: {
                        SettingsLabel(title: "Theme", symbol: "circle.lefthalf.filled")
                    }
                }

                Section("Subscription") {
                    LabeledContent {
                        Text(model.entitled ? "Active" : "Not subscribed")
                            .foregroundStyle(model.entitled ? Theme.accent : Theme.secondary)
                    } label: {
                        SettingsLabel(title: "Status", symbol: "checkmark.seal")
                    }
                    Button(action: restore) {
                        SettingsLabel(title: store.isWorking ? "Restoring…" : "Restore purchases", symbol: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button { showsManage = true } label: {
                        SettingsLabel(title: "Manage subscription", symbol: "creditcard")
                    }
                }

                Section("About") {
                    Button { openURL(AppConfig.termsURL) } label: {
                        SettingsLabel(title: "Terms of use", symbol: "doc.text")
                    }
                    Button { openURL(AppConfig.privacyURL) } label: {
                        SettingsLabel(title: "Privacy policy", symbol: "hand.raised")
                    }
                    Button { requestReview() } label: {
                        SettingsLabel(title: "Rate the app", symbol: "star")
                    }
                    Button { openURL(contactURL) } label: {
                        SettingsLabel(title: "Contact us", symbol: "envelope")
                    }
                    LabeledContent {
                        Text("\(AppConfig.version) (\(AppConfig.build))")
                            .foregroundStyle(Theme.secondary)
                    } label: {
                        SettingsLabel(title: "Version", symbol: "info.circle")
                    }
                }

                Section("Data") {
                    Button(role: .destructive) { confirmsDeleteAll = true } label: {
                        SettingsLabel(title: "Delete all habits", symbol: "trash", isDestructive: true)
                    }
                    .confirmationDialog("Delete all habits?", isPresented: $confirmsDeleteAll, titleVisibility: .visible) {
                        Button("Delete all", role: .destructive, action: deleteAll)
                    } message: {
                        Text("Every habit and check-in is removed. This cannot be undone.")
                    }
                }

                #if DEBUG
                Section("Development") {
                    Button { confirmsSample = true } label: {
                        SettingsLabel(title: "Load sample data", symbol: "square.grid.3x3.fill")
                    }
                    .confirmationDialog("Load sample data?", isPresented: $confirmsSample, titleVisibility: .visible) {
                        Button("Load", action: loadSample)
                    } message: {
                        Text("Replaces your habits with five sample habits and a few months of check-ins.")
                    }
                    Button(role: .destructive) { confirmsReset = true } label: {
                        SettingsLabel(title: "Reset app", symbol: "arrow.counterclockwise", isDestructive: true)
                    }
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: resetApp)
                    } message: {
                        Text("Clears onboarding, the mock subscription, reminders and all habits.")
                    }
                }
                #endif
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .textCase(nil)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .alert("Notifications are off", isPresented: $showsPermissionDenied) {
                Button("Not now", role: .cancel) {}
                Button("Open Settings", action: openSystemSettings)
            } message: {
                Text("Allow notifications for \(AppConfig.name) in the Settings app to get reminders.")
            }
            .onChange(of: model.remindersEnabled) { _, isOn in
                Task { await remindersChanged(isOn) }
            }
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    /// Asks for permission the first time reminders are switched on; turns the switch back off when refused.
    private func remindersChanged(_ isOn: Bool) async {
        guard isOn else {
            ReminderScheduler.cancelAll()
            return
        }
        guard await ReminderScheduler.requestPermission() else {
            model.remindersEnabled = false
            showsPermissionDenied = true
            return
        }
        await ReminderScheduler.syncAll(habits.map(\.reminderPlan), enabled: true)
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }

    private func deleteAll() {
        model.dataGeneration += 1
        HabitActions.deleteAll(in: context)
    }

    private func loadSample() {
        model.dataGeneration += 1
        let plans = SampleData.load(in: context)
        let enabled = model.remindersEnabled
        Task { await ReminderScheduler.syncAll(plans, enabled: enabled) }
    }

    private func resetApp() {
        model.dataGeneration += 1
        HabitActions.deleteAll(in: context)
        store.resetMock()
        model.reset()
    }
}
