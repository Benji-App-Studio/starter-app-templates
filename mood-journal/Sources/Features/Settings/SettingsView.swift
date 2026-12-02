import StoreKit
import SwiftData
import SwiftUI

/// The journal's own rows (the daily reminder and its hour, erasing data) above the rows every
/// template keeps: Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(ReminderStore.self) private var reminders
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @State private var reminderOn = false
    @State private var isTurningOn = false
    @State private var showsReminderTime = false
    @State private var permission: ReminderPermissionMode?
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsErase = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        let hour = reminders.hour(answer: model.answer("checkInTime"))
        Form {
            Section {
                Toggle(isOn: $reminderOn) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Daily reminder")
                        Text(reminderDetail(hour: hour))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .disabled(isTurningOn)
                if reminders.isEnabled && reminders.access == .denied {
                    Button("Allow notifications in iOS Settings", systemImage: "bell.slash", action: openSystemSettings)
                }
                Button { showsReminderTime = true } label: {
                    LabeledContent("Reminder time", value: DayKey.hour(hour))
                }
            } header: {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text("Settings")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Journal")
                }
                .textCase(nil)
            }

            Section("Appearance") {
                Picker("Theme", selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                }
            }

            Section("Subscription") {
                LabeledContent("Status", value: model.entitled ? "Active" : "Not subscribed")
                Button(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise", action: restore)
                    .disabled(store.isWorking)
                Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
            }

            Section("About") {
                Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                Button("Rate the app", systemImage: "star") { requestReview() }
                Button("Contact us", systemImage: "envelope", action: contact)
                LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
            }

            Section("Data") {
                Button("Erase all check-ins", systemImage: "eraser", role: .destructive) { confirmsErase = true }
                    .confirmationDialog("Erase every check-in?", isPresented: $confirmsErase, titleVisibility: .visible) {
                        Button("Erase", role: .destructive, action: eraseAll)
                    } message: {
                        Text("All moods, tags and notes on this device are deleted. This cannot be undone.")
                    }
            }

            #if DEBUG
            Section("Development") {
                Button("Load sample data", systemImage: "square.grid.3x3") { SampleData.load(into: context) }
                Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) { confirmsReset = true }
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: reset)
                    } message: {
                        Text("Clears onboarding and the mock subscription. Your check-ins stay.")
                    }
            }
            #endif
        }
        .foregroundStyle(Theme.ink)
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .onAppear { reminderOn = reminders.isEnabled }
        .task { await reminders.refreshAccess() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await reminders.refreshAccess() } }
        }
        .onChange(of: reminderOn) { _, isOn in toggleReminder(isOn, hour: hour) }
        .sensoryFeedback(.success, trigger: reminders.isEnabled) { old, new in !old && new }
        .sheet(isPresented: $showsReminderTime, onDismiss: syncSwitch) { ReminderTimeSheet() }
        .sheet(item: $permission, onDismiss: syncSwitch) { mode in
            ReminderPermissionView(hour: hour, mode: mode) { _ in permission = nil }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Theme.paper)
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
    }

    private func reminderDetail(hour: Int) -> String {
        guard reminders.isEnabled else { return "A quiet nudge to check in" }
        if reminders.access == .denied {
            return "Set for \(DayKey.hour(hour)), but notifications are off in iOS Settings, so it cannot arrive"
        }
        return "Every day at \(DayKey.hour(hour))"
    }

    /// Opens a mail to the support address from `Config/App.xcconfig`; with no mail app, says where to write.
    private func contact() {
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = AppConfig.supportEmail
        parts.queryItems = [URLQueryItem(name: "subject", value: "\(AppConfig.name) feedback")]
        let fallback = Notice(title: "No mail app found", message: "Write to \(AppConfig.supportEmail) from any mail app.")
        guard let url = parts.url else {
            notice = fallback
            return
        }
        openURL(url) { accepted in
            if !accepted { notice = fallback }
        }
    }

    /// Turning the switch on never shows the system prompt cold. With notifications already allowed
    /// it schedules at once; otherwise the pre-prompt (or the denied state) opens, and the switch
    /// follows whatever the person decides there.
    private func toggleReminder(_ isOn: Bool, hour: Int) {
        guard isOn != reminders.isEnabled else { return }
        guard isOn else {
            reminders.disable()
            return
        }
        isTurningOn = true
        Task {
            defer { isTurningOn = false }
            await reminders.refreshAccess()
            guard reminders.access == .allowed else {
                permission = ReminderPermissionMode(access: reminders.access)
                return
            }
            if await !reminders.turnOn(hour: hour) {
                reminderOn = false
                notice = Notice(title: "Reminder not set", message: "iOS did not take the reminder. Turn the switch on again in a moment.")
            }
        }
    }

    /// After a reminder sheet closes, the switch shows what actually happened.
    private func syncSwitch() {
        reminderOn = reminders.isEnabled
    }

    private func eraseAll() {
        context.deleteAllCheckIns()
        DraftStore.clearAll()
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func reset() {
        store.resetMock()
        model.reset()
        DraftStore.clearAll()
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}
