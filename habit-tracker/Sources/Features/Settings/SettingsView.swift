import SwiftData
import SwiftUI

/// Settings: Pro, habits, appearance, reminders, purchases, help and legal, data, and a Development
/// section in debug builds for sample data and a full reset.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @State private var notice: Notice?
    @State private var reminderPrompt: ReminderPromptMode?
    @State private var confirmingDelete = false
    @State private var remindersOn = false

    var body: some View {
        @Bindable var model = model
        List {
            if !model.entitled {
                Section {
                    Button { model.paywallRequest = true } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            Image("art-paywall").resizable().scaledToFit()
                                .frame(width: Theme.Size.avatar, height: Theme.Size.avatar)
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(PaywallConfig.headline).font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                                Text("Unlimited habits, reports and more").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                            }
                        }
                    }
                    .listRowBackground(Theme.wash)
                }
            }

            Section("Habits") {
                NavigationLink("Habit Manager") { HabitManagerView() }
                Toggle("Reminders", isOn: $remindersOn)
                    .onChange(of: remindersOn) { _, on in setReminders(on) }
            }

            Section("Appearance") {
                Picker("Theme", selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }
            }

            Section("Subscription") {
                Button("Restore purchases") {
                    Task { notice = await store.restore() }
                }
                .disabled(store.isWorking)
                if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                    Button("Manage subscription") { openURL(url) }
                }
            }

            Section("About") {
                if let contact = AppConfig.contactURL {
                    Button("Contact us") { openURL(contact) }
                }
                Button("Terms of Use") { openURL(AppConfig.termsURL) }
                Button("Privacy Policy") { openURL(AppConfig.privacyURL) }
                LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
            }

            Section {
                Button("Delete all data", role: .destructive) { confirmingDelete = true }
            } footer: {
                Text("Habits, history and moods are kept only on this iPhone.")
            }

            #if DEBUG
            Section("Development") {
                Button("Load sample data") {
                    model.dataGeneration += 1
                    let plans = SampleData.load(in: context)
                    Task { await ReminderScheduler.syncAll(plans, enabled: model.remindersEnabled) }
                }
                Button("Reset purchases (mock)") {
                    store.resetMock()
                    model.entitled = false
                }
                Button("Reset app", role: .destructive) {
                    model.dataGeneration += 1
                    HabitActions.deleteAll(in: context)
                    store.resetMock()
                    model.reset()
                }
            }
            #endif
        }
        .scrollContentBackground(.hidden)
        // Room for the floating smiley under the last row.
        .contentMargins(.bottom, Theme.Size.moodButton + Theme.Spacing.md, for: .scrollContent)
        .background(Theme.background)
        .font(Theme.Typeface.body)
        .tint(Theme.accent)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .noticeAlert($notice)
        .sheet(item: $reminderPrompt, onDismiss: { remindersOn = model.remindersEnabled }) { mode in
            ReminderPromptSheet(mode: mode)
        }
        .sensoryFeedback(.warning, trigger: confirmingDelete) { _, showing in showing }
        .confirmationDialog("Delete all data?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive) {
                model.dataGeneration += 1
                HabitActions.deleteAll(in: context)
            }
        } message: {
            Text("Every habit, its history and every mood will be removed. This cannot be undone.")
        }
        .onAppear { remindersOn = model.remindersEnabled }
    }

    private func setReminders(_ on: Bool) {
        guard on != model.remindersEnabled else { return }
        if on {
            Task {
                reminderPrompt = await ReminderSetup.begin(model: model, context: context)
                if reminderPrompt == nil { remindersOn = model.remindersEnabled }
            }
        } else {
            ReminderSetup.disable(model: model)
        }
    }
}
