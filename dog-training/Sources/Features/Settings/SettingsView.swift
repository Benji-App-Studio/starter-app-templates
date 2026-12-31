import StoreKit
import SwiftData
import SwiftUI

/// Settings, pushed from the profile: the training reminder, units, appearance, subscription,
/// about, data, and in debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(WalkTracker.self) private var tracker
    @Environment(SoundPlayer.self) private var sounds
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
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                SettingsSection(title: "Reminders") {
                    Toggle(isOn: $reminderOn) {
                        SettingsRow(title: "Training reminder", symbol: "bell", showsChevron: false)
                    }
                    .tint(Theme.accent)
                    if reminderOn {
                        ReminderEditor(reminder: $model.reminder)
                            .padding(.vertical, Theme.Spacing.md)
                            .transition(Unfold())
                    }
                } footer: {
                    if permission == .needsSettings {
                        NotificationsOffNote(onOpenSettings: openSystemSettings)
                            .padding(.horizontal, Theme.Spacing.xs)
                    }
                }

                SettingsSection(title: "Preferences") {
                    NavigationLink {
                        OptionListView(title: "Distance",
                                       options: [(true, "Kilometers"), (false, "Miles")],
                                       selection: $model.usesKilometres,
                                       note: "Used for walks and their totals.")
                    } label: {
                        SettingsRow(title: "Distance", symbol: "ruler",
                                    value: model.usesKilometres ? "Kilometers" : "Miles")
                    }
                    NavigationLink {
                        OptionListView(title: "Theme",
                                       options: Appearance.allCases.map { ($0, $0.title) },
                                       selection: $model.appearance,
                                       note: "System follows your iPhone's light and dark setting.")
                    } label: {
                        SettingsRow(title: "Theme", symbol: "circle.lefthalf.filled", value: model.appearance.title)
                    }
                }

                SettingsSection(title: "Subscription") {
                    SettingsRow(title: "Status", symbol: "checkmark.seal",
                                value: model.entitled ? "PRO" : "Free", showsChevron: false)
                        .accessibilityElement(children: .combine)
                    if !model.entitled {
                        Button { model.presentPaywall() } label: {
                            SettingsRow(title: "Upgrade to PRO", symbol: "sparkles", tint: Theme.caramel)
                        }
                    }
                    Button { Task { notice = await store.restore() } } label: {
                        SettingsRow(title: store.isRestoring ? "Restoring…" : "Restore purchases",
                                    symbol: "arrow.clockwise", showsChevron: false)
                    }
                    .disabled(store.isWorking)
                    Button { showsManage = true } label: {
                        SettingsRow(title: "Manage subscription", symbol: "creditcard")
                    }
                }

                SettingsSection(title: "About") {
                    Button { openURL(AppConfig.termsURL) } label: {
                        SettingsRow(title: "Terms of use", symbol: "doc.text")
                    }
                    Button { openURL(AppConfig.privacyURL) } label: {
                        SettingsRow(title: "Privacy policy", symbol: "hand.raised")
                    }
                    Button { requestReview() } label: {
                        SettingsRow(title: "Rate the app", symbol: "star")
                    }
                    Button(action: contact) {
                        SettingsRow(title: "Contact us", symbol: "envelope")
                    }
                    SettingsRow(title: "Version", symbol: "info.circle",
                                value: "\(AppConfig.version) (\(AppConfig.build))", showsChevron: false)
                        .monospacedDigit()
                        .accessibilityElement(children: .combine)
                }

                SettingsSection(title: "Data") {
                    Button { confirmsDeleteData = true } label: {
                        SettingsRow(title: "Delete all data", symbol: "trash", showsChevron: false, isDestructive: true)
                    }
                    .confirmationDialog("Delete all data?", isPresented: $confirmsDeleteData, titleVisibility: .visible) {
                        Button("Delete", role: .destructive, action: deleteData)
                    } message: {
                        Text("Deletes \(model.dog.name)'s profile and photo, lessons, training sessions, walks, events, health checks and moments, and stops all reminders. The app starts again from the beginning; your subscription stays. This cannot be undone.")
                    }
                }

                #if DEBUG
                SettingsSection(title: "Development") {
                    Button {
                        SampleData.load(into: context, model: model)
                        loads += 1
                    } label: {
                        SettingsRow(title: "Load sample data", symbol: "chart.bar", showsChevron: false)
                    }
                    Button { confirmsResetApp = true } label: {
                        SettingsRow(title: "Reset app", symbol: "arrow.counterclockwise", showsChevron: false, isDestructive: true)
                    }
                    .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: resetApp)
                    } message: {
                        Text("Clears onboarding, the dog's profile and the mock subscription. Records stay.")
                    }
                }
                #endif
            }
            .buttonStyle(PressStyle())
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
            .motion(Motion.unfold, value: reminderOn)
        }
        .scrollIndicators(.hidden)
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
    }

    /// Opens a new mail; without a mail app the address is shown instead.
    private func contact() {
        guard let url = AppConfig.contactURL else { return }
        openURL(url) { opened in
            if !opened { notice = Notice(title: "Write to us", message: AppConfig.supportEmail, pose: .phone) }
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
        _ = tracker.stop()
        sounds.stop()
        DataReset.deleteAll(in: context)
        Reminders.cancelAll()
        resets += 1
        model.reset(keepsSubscription: true)
    }

    private func resetApp() {
        _ = tracker.stop()
        sounds.stop()
        store.resetMock()
        Reminders.cancelAll()
        model.reset()
    }
}
