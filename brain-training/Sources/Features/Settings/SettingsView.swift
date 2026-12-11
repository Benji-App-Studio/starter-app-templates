import StoreKit
import SwiftData
import SwiftUI

/// Settings, pushed from the Brain tab: the workout reminder, haptics and appearance, the
/// subscription, about, data, and in debug builds Load sample data and Reset app.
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
    /// The daily goal from onboarding, editable here; it sets how many games the workout has.
    @State private var dailyGoal = "10"

    var body: some View {
        @Bindable var model = model
        List {
            Section {
                Toggle(isOn: $reminderOn) {
                    Label("Daily workout reminder", systemImage: "bell")
                }
                .accessibilityIdentifier("settings-reminder")
                if reminderOn {
                    DatePicker(selection: $model.reminder.time, displayedComponents: .hourAndMinute) {
                        Label("Time", systemImage: "clock")
                    }
                }
            } header: {
                Text("Reminders")
            } footer: {
                if permission == .needsSettings {
                    NotificationsOffNote(onOpenSettings: openSystemSettings)
                }
            }

            Section {
                Toggle(isOn: $model.hapticsOn) {
                    Label("Game haptics", systemImage: "iphone.radiowaves.left.and.right")
                }
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                } label: {
                    Label("Theme", systemImage: "circle.lefthalf.filled")
                }
                .accessibilityIdentifier("settings-theme")
                Picker(selection: $dailyGoal) {
                    Text("5 min · 3 games").tag("5")
                    Text("10 min · 4 games").tag("10")
                    Text("20 min · 5 games").tag("20")
                } label: {
                    Label("Daily goal", systemImage: "target")
                }
            } header: {
                Text("Preferences")
            } footer: {
                Text("Haptics are the taps you feel for right and wrong answers and the countdown.")
            }

            Section("Subscription") {
                LabeledContent {
                    Text(model.entitled ? "Pro" : "Free").foregroundStyle(model.entitled ? Theme.success : Theme.muted)
                } label: {
                    Label("Status", systemImage: "checkmark.seal")
                }
                if !model.entitled {
                    Button { model.presentPaywall() } label: {
                        Label("Upgrade to Pro", systemImage: "sparkles")
                    }
                    .accessibilityIdentifier("settings-upgrade")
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
                .accessibilityIdentifier("settings-delete")
                .confirmationDialog("Delete all data?", isPresented: $confirmsDeleteData, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: deleteData)
                } message: {
                    Text("Deletes every game score, workout, self-check and achievement, and turns reminders off. This cannot be undone.")
                }
            }

            #if DEBUG
            Section("Development") {
                Button {
                    SampleData.load(into: context)
                    loads += 1
                } label: {
                    Label("Load sample data", systemImage: "chart.bar")
                }
                .accessibilityIdentifier("settings-sample")
                Button(role: .destructive) { confirmsResetApp = true } label: {
                    Label("Reset app", systemImage: "arrow.counterclockwise")
                }
                .accessibilityIdentifier("settings-reset")
                .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                    Button("Reset", role: .destructive, action: resetApp)
                } message: {
                    Text("Clears onboarding answers, preferences, reminders and the mock subscription. Scores stay.")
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
        .sensoryFeedback(.success, trigger: loads)
        .sensoryFeedback(.selection, trigger: reminderOn)
        .onAppear {
            reminderOn = model.reminder.isOn
            dailyGoal = model.answer(OnboardingConfig.dailyGoalID) ?? "10"
        }
        .onChange(of: dailyGoal) { _, value in model.setAnswer(value, for: OnboardingConfig.dailyGoalID) }
        .task { permission = await Reminders.currentPermission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { permission = await Reminders.currentPermission() } }
        }
        .onChange(of: reminderOn) { _, on in applyReminder(on) }
        .onChange(of: model.reminder) { _, reminder in
            Task { await Reminders.applyDaily(reminder) }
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
