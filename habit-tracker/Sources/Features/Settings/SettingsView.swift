import StoreKit
import SwiftData
import SwiftUI

/// Settings: reminders and theme, the subscription, help and legal, the data, and in debug builds
/// sample data and a full reset.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @State private var notice: Notice?
    @State private var reminderPrompt: ReminderPromptMode?
    @State private var isDeleting = false
    @State private var remindersOn = false
    /// Reminders are on here, but iOS does not let them through.
    @State private var isBlocked = false

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                SettingsGroup(title: "App", footer: reminderNote) {
                    Toggle("Reminders", isOn: $remindersOn)
                    if isBlocked {
                        SettingsButton(title: "Allow notifications", color: Theme.accent) {
                            Task { reminderPrompt = await ReminderSetup.begin(model: model, context: context) }
                        }
                    }
                    LabeledContent("Theme") {
                        Picker("Theme", selection: $model.appearance) {
                            ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                        }
                        .tint(Theme.secondary)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .padding(.trailing, -Theme.Spacing.sm)
                    }
                }
                SettingsGroup(title: "Subscription") {
                    LabeledContent("Status", value: model.entitled ? "\(AppConfig.name) Pro" : "Free")
                    if !model.entitled {
                        SettingsButton(title: "See \(AppConfig.name) Pro", color: Theme.accent) { model.paywallRequest = .everything }
                    }
                    SettingsButton(title: "Restore purchases") { Task { notice = await store.restore() } }
                        .disabled(store.isWorking)
                    if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                        SettingsButton(title: "Manage subscription") { openURL(url) }
                    }
                }
                SettingsGroup(title: "About") {
                    SettingsButton(title: "Rate the app") { requestReview() }
                    if let contact = AppConfig.contactURL {
                        SettingsButton(title: "Contact us") { openURL(contact) }
                    }
                    SettingsButton(title: "Terms of use") { openURL(AppConfig.termsURL) }
                    SettingsButton(title: "Privacy policy") { openURL(AppConfig.privacyURL) }
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }
                SettingsGroup(title: "Your data", footer: "Your habits, days, memos and moods are kept only on this iPhone.") {
                    SettingsButton(title: "Delete all data", color: Theme.danger) { isDeleting = true }
                }
                #if DEBUG
                SettingsGroup(title: "Development") {
                    SettingsButton(title: "Load sample data") {
                        model.dataGeneration += 1
                        SampleData.load(in: context)
                    }
                    SettingsButton(title: "Reset purchases (mock)") {
                        store.resetMock()
                        model.entitled = false
                    }
                    SettingsButton(title: "Reset app", color: Theme.danger) {
                        deleteData()
                        store.resetMock()
                        model.reset()
                    }
                }
                #endif
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .noticeAlert($notice)
        .sheet(item: $reminderPrompt, onDismiss: { remindersOn = model.remindersEnabled }) { ReminderPromptSheet(mode: $0) }
        .sensoryFeedback(.warning, trigger: isDeleting) { _, new in new }
        .confirmationDialog("Delete all data?", isPresented: $isDeleting, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive, action: deleteData)
        } message: {
            Text("Every habit with its days, memos and prints, every mood, your name, your answers and all reminders go. This cannot be undone. Your subscription stays.")
        }
        .onAppear { remindersOn = model.remindersEnabled }
        .onChange(of: remindersOn) { _, on in setReminders(on) }
        .task(id: [scenePhase == .active, model.remindersEnabled]) {
            let access = await ReminderScheduler.access()
            isBlocked = model.remindersEnabled && access != .allowed
        }
    }

    private var reminderNote: String {
        isBlocked
            ? "Notifications are off in iOS Settings, so no reminder can reach you."
            : "Each habit has its own time. A reminder comes only on the days a habit is due."
    }

    private func deleteData() {
        model.dataGeneration += 1
        HabitActions.deleteAll(in: context)
        model.forgetPerson()
        ReminderScheduler.refresh(from: context)
    }

    private func setReminders(_ on: Bool) {
        guard on != model.remindersEnabled else { return }
        if on {
            Task { reminderPrompt = await ReminderSetup.begin(model: model, context: context) }
        } else {
            ReminderSetup.disable(model: model, context: context)
        }
    }
}
