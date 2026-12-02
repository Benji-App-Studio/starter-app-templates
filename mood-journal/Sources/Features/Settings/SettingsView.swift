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
    @State private var reminderOn = false
    @State private var showsReminderTime = false
    @State private var showsDenied = false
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
                        Text(reminders.isEnabled ? "Every day at \(DayKey.hour(hour))" : "A quiet nudge to check in")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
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
                Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
            }

            Section("Data") {
                Button("Erase all check-ins", systemImage: "eraser", role: .destructive) { confirmsErase = true }
                    .confirmationDialog("Erase every check-in?", isPresented: $confirmsErase, titleVisibility: .visible) {
                        Button("Erase", role: .destructive) { context.deleteAllCheckIns() }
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
        .onChange(of: reminderOn) { _, isOn in toggleReminder(isOn, hour: hour) }
        .sheet(isPresented: $showsReminderTime) { ReminderTimeSheet() }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .alert("Notifications are off", isPresented: $showsDenied) {
            Button("Open Settings", action: openSystemSettings)
            Button("Not now", role: .cancel) {}
        } message: {
            Text("Allow notifications for \(AppConfig.name) in iOS Settings to get a daily reminder.")
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    /// Turning the switch on asks for permission; a refusal turns it back off and explains why.
    private func toggleReminder(_ isOn: Bool, hour: Int) {
        guard isOn != reminders.isEnabled else { return }
        guard isOn else {
            reminders.disable()
            return
        }
        Task {
            if await !reminders.enable(hour: hour) {
                reminderOn = false
                showsDenied = true
            }
        }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func reset() {
        store.resetMock()
        model.reset()
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}
