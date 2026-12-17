import StoreKit
import SwiftData
import SwiftUI

/// The reminder, appearance, subscription, about, data, and in debug builds Load sample data and
/// Reset app.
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
        NavigationStack {
            List {
                Section {
                    Toggle(isOn: $reminderOn) {
                        Label("Daily reminder", systemImage: "bell")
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
                    NavigationLink {
                        ExerciseSettingsView()
                    } label: {
                        LabeledContent {
                            Text("\(model.restSeconds) s rest")
                        } label: {
                            Label("Exercise settings", systemImage: "slider.horizontal.3")
                        }
                    }
                    Picker(selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    } label: {
                        Label("Theme", systemImage: "circle.lefthalf.filled")
                    }
                }

                Section("Subscription") {
                    LabeledContent {
                        Text(model.entitled ? "Premium" : "Free")
                            .foregroundStyle(model.entitled ? Theme.gold : Theme.muted)
                    } label: {
                        Label("Status", systemImage: "checkmark.seal")
                    }
                    if !model.entitled {
                        Button { model.showUpgrade() } label: {
                            Label("Upgrade to Premium", systemImage: "crown")
                        }
                    }
                    Button { Task { notice = await store.restore() } } label: {
                        Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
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
                    Button { openURL(contactURL) } label: { Label("Contact us", systemImage: "envelope") }
                    LabeledContent {
                        Text("\(AppConfig.version) (\(AppConfig.build))").monospacedDigit()
                    } label: {
                        Label("Version", systemImage: "info.circle")
                    }
                }

                Section {
                    Button(role: .destructive) { confirmsDeleteData = true } label: {
                        Label("Delete all data", systemImage: "trash")
                    }
                } header: {
                    Text("Data")
                } footer: {
                    Text("Everything stays on this iPhone. Nothing is uploaded.")
                }

                #if DEBUG
                Section("Development") {
                    Button {
                        SampleData.load(into: context)
                        loads += 1
                    } label: {
                        Label("Load sample data", systemImage: "chart.bar")
                    }
                    Button(role: .destructive) { confirmsResetApp = true } label: {
                        Label("Reset app", systemImage: "arrow.counterclockwise")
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
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .confirmationDialog("Delete all data?", isPresented: $confirmsDeleteData, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: deleteData)
            } message: {
                Text("Deletes every session, your progress and plan ticks, and turns the reminder off. This cannot be undone.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                Button("Reset", role: .destructive, action: resetApp)
            } message: {
                Text("Clears onboarding, your answers, the offer timer and the mock subscription. Sessions stay.")
            }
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
                Task { await Reminders.apply(reminder) }
            }
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.privacyURL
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
        model.savedArticles = []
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
