import StoreKit
import SwiftData
import SwiftUI

/// Settings, behind the gear on Today and Mine: your cycle, reminders, the Today screen,
/// appearance, the subscription, about, and deleting your data. The plug-and-play rows every
/// template keeps (restore, manage, terms, privacy, contact, version) stay as they were.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dismiss) private var dismiss
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var deleted = false
    @State private var showsEditPeriod = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section("My cycle") {
                    Picker("Goal", selection: $model.goal) {
                        ForEach(Goal.allCases) { Text($0.title).tag($0) }
                    }
                    Stepper("Period length: \(model.periodLength) days", value: $model.periodLength, in: 1...14)
                    Stepper("Cycle length: \(model.cycleLength) days", value: $model.cycleLength, in: 15...60)
                    Picker("Year of birth", selection: $model.birthYear) {
                        ForEach((1950...Calendar.current.component(.year, from: .now) - 8).reversed(), id: \.self) { year in
                            Text(String(year)).tag(year)
                        }
                    }
                    Button("Edit period dates", systemImage: "drop") { showsEditPeriod = true }
                }

                ReminderSection(notice: $notice)

                Section {
                    Picker("Background", selection: $model.homeTheme) {
                        ForEach(HomeTheme.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("Buddy", selection: $model.buddy) {
                        ForEach(Buddy.allCases) { Text($0.title).tag($0) }
                    }
                    Toggle("Chance of getting pregnant", isOn: $model.showsFertility)
                    Toggle("Next ovulation", isOn: $model.showsOvulation)
                } header: {
                    Text("Today screen")
                } footer: {
                    if model.onBirthControl {
                        Text("Fertility predictions stay hidden while you're on hormonal birth control.")
                    }
                }

                Section("Appearance") {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                }

                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Pro" : "Free")
                    if !model.entitled {
                        Button("Get \(AppConfig.name) Pro", systemImage: "sparkles") {
                            dismiss()
                            model.presentPaywall(.plans)
                        }
                    }
                    Button {
                        Task { notice = await store.restore() }
                    } label: {
                        Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                }

                Section {
                    Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                    Button("Rate the app", systemImage: "star") { requestReview() }
                    Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                } header: {
                    Text("About")
                } footer: {
                    Text("\(AppConfig.name) keeps everything on this phone. There is no account and nothing is uploaded. Predictions are estimates, not medical advice or birth control.")
                }

                Section {
                    Button("Delete all data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "tray.and.arrow.down") {
                        SampleData.load(into: context)
                        notice = Notice(title: "Sample data loaded", message: "Five months of periods, symptoms, water, weight and workouts.")
                    }
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                        confirmsReset = true
                    }
                }
                #endif
            }
            .tint(Theme.accent)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .sheet(isPresented: $showsEditPeriod) {
                EditPeriodSheet()
            }
            .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) {
                    DayLogs.deleteAll(in: context)
                    Reminders.cancelAll()
                    model.periodReminder = false
                    model.fertileReminder = false
                    model.dailyLogReminder = false
                    deleted.toggle()
                    notice = Notice(title: "All data deleted",
                                    message: "Your logs are gone and reminders are off. Your settings stay as they were.")
                }
            } message: {
                Text("Every period, symptom and note on this phone is removed. This can't be undone.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    DayLogs.deleteAll(in: context)
                    Reminders.cancelAll()
                    store.resetMock()
                    model.reset()
                }
            } message: {
                Text("Deletes your logs, clears onboarding and the mock subscription.")
            }
            .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
            .sensoryFeedback(.success, trigger: deleted)
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }
}
