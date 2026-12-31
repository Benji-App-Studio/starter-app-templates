import StoreKit
import SwiftData
import SwiftUI

/// Lithe's own rows (training, reminders, Apple Health, data) above the rows every template keeps:
/// Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dismiss) private var dismiss
    @State private var showsManage = false
    @State private var showsPaywall = false
    @State private var notice: Notice?
    @State private var confirmsReset = false
    @State private var confirmsDelete = false
    @State private var reminderTime = Date.now
    @State private var reminderOn = false
    @State private var healthOn = false
    @State private var health = HealthWriter()

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Group {
                    Section {
                        Picker("Level", selection: $model.level) {
                            ForEach(Level.allCases) { Text($0.title).tag($0) }
                        }
                        Picker("Noa's voice", selection: $model.voiceLevel) {
                            ForEach(VoiceLevel.allCases) { Text($0.title).tag($0) }
                        }
                        Toggle("Tips before a class", isOn: $model.showsClassTips)
                    } header: {
                        Text("Training")
                    } footer: {
                        Text("Your level sets how long each pose is held. You can change Noa's voice and its volume during a class too.")
                    }

                    Section {
                        Toggle("Daily reminder", isOn: $reminderOn)
                        if model.reminderOn {
                            DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        }
                    } header: {
                        Text("Reminders")
                    } footer: {
                        Text("One a day, and none on a day you already stretched. Classes you schedule have their own reminder.")
                    }

                    Section {
                        Toggle("Save to Apple Health", isOn: $healthOn)
                            .disabled(!HealthWriter.isAvailable)
                    } header: {
                        Text("Apple Health")
                    } footer: {
                        Text(HealthWriter.isAvailable
                             ? "Saves each finished class as a flexibility workout with its length and calories. \(AppConfig.name) reads nothing from Health."
                             : "Apple Health is not available on this device.")
                    }

                    Section("Appearance") {
                        Picker("Theme", selection: $model.appearance) {
                            ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                        }
                    }

                    Section("Subscription") {
                        LabeledContent("Status", value: model.entitled ? "\(AppConfig.name) Pro" : "Free")
                        if !model.entitled {
                            Button("See \(AppConfig.name) Pro", systemImage: "sparkles") { showsPaywall = true }
                        }
                        Button {
                            Task { notice = await store.restore() }
                        } label: {
                            Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                        }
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

                    Section {
                        Button("Delete my data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                    } footer: {
                        Text("Everything \(AppConfig.name) stores stays on this iPhone: classes, photos, milestones, favorites and your schedule.")
                    }

                    #if DEBUG
                    Section("Development") {
                        Toggle("Quick timers (5 s holds)", isOn: $model.quickTimers)
                        Button("Load sample data", systemImage: "tray.and.arrow.down") {
                            SampleData.load(into: context, model: model)
                            notice = Notice(title: "Sample data loaded",
                                            message: "About three weeks of classes, a program in progress, favorites, a scheduled class, photos and milestones.")
                        }
                        Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                            confirmsReset = true
                        }
                    }
                    #endif
                }
                .listRowBackground(Theme.surface)
            }
            .scrollContentBackground(.hidden)
            .presentationBackground(Theme.background)
            .background(Theme.background)
            .foregroundStyle(Theme.ink)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .sheet(isPresented: $showsPaywall) {
                PaywallView(topic: .everything) { showsPaywall = false }
            }
            .noticeAlert($notice)
            .confirmationDialog("Delete all your data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete data", role: .destructive) {
                    deleteData()
                    notice = Notice(title: "Your data is deleted",
                                    message: "Your history, your name and your body details are gone from this iPhone.")
                }
            } message: {
                Text("Classes, points, progress photos, milestones, favorites, scheduled classes and your name, sex, birth date, weight and height are removed. Your level, your goal and the other answers you gave Noa, and your settings stay. Workouts already saved to Apple Health stay there.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    model.reminderOn = false
                    deleteData()
                    Reminders.cancelAll()
                    store.resetMock()
                    model.reset()
                }
            } message: {
                Text("Clears onboarding, the mock subscription and all your data.")
            }
            .onAppear {
                reminderTime = ReminderClock.date(from: model.reminderMinutes)
                reminderOn = model.reminderOn
                healthOn = model.healthOn
            }
            .onChange(of: model.entitled) { _, entitled in
                if entitled { showsPaywall = false }
            }
            .onChange(of: reminderTime) { _, value in
                model.reminderMinutes = ReminderClock.minutes(from: value)
            }
            .onChange(of: reminderOn) { _, wantsOn in setReminder(wantsOn) }
            .onChange(of: healthOn) { _, wantsOn in setHealth(wantsOn) }
            .sensoryFeedback(.selection, trigger: model.level)
        }
    }

    /// Notification permission is asked the first time reminders are switched on, not at launch.
    private func setReminder(_ wantsOn: Bool) {
        guard wantsOn != model.reminderOn else { return }
        guard wantsOn else {
            model.reminderOn = false
            return
        }
        Task {
            if await Reminders.requestPermission() == .granted {
                model.reminderOn = true
            } else {
                reminderOn = false
                notice = Notice(title: "Notifications are off",
                                message: "Allow notifications for \(AppConfig.name) in the Settings app to get a daily reminder.")
            }
        }
    }

    private func setHealth(_ wantsOn: Bool) {
        guard wantsOn != model.healthOn else { return }
        guard wantsOn else {
            model.healthOn = false
            return
        }
        Task {
            if await health.requestAccess() {
                model.healthOn = true
            } else {
                healthOn = false
                notice = Notice(title: "Apple Health is off",
                                message: "Allow \(AppConfig.name) to save workouts in the Health app, under Sharing, then try again.")
            }
        }
    }

    private func deleteData() {
        Reminders.cancelAll()
        deleteAll(ClassSession.self)
        deleteAll(ProgressPhoto.self)
        deleteAll(ReportedAchievement.self)
        deleteAll(ScheduledClass.self)
        deleteAll(FavoriteClass.self)
        try? context.save()
        model.activeProgramID = nil
        model.clearPersonalDetails()
    }

    /// Deletes item by item so open lists update straight away.
    private func deleteAll<Model: PersistentModel>(_ type: Model.Type) {
        for item in (try? context.fetch(FetchDescriptor<Model>())) ?? [] {
            context.delete(item)
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }
}
