import StoreKit
import SwiftData
import SwiftUI

/// Rally's own rows (workout, reminders, Apple Health, data) above the rows every template keeps:
/// Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsManage = false
    @State private var showsVoice = false
    @State private var showsTimes = false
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
                        LabeledContent("Name") {
                            TextField("Name", text: $model.name, prompt: Text("Your name"))
                                .textContentType(.givenName)
                                .multilineTextAlignment(.trailing)
                                .submitLabel(.done)
                        }
                        Picker("Goal", selection: $model.goal) {
                            ForEach(Goal.allCases) { Text($0.title).tag($0) }
                        }
                        Picker("Partner", selection: $model.partner) {
                            ForEach(Partner.allCases) { Text($0.name).tag($0) }
                        }
                        Picker("Level", selection: $model.level) {
                            ForEach(FitnessLevel.allCases) { Text($0.title).tag($0) }
                        }
                        Button { showsTimes = true } label: {
                            sheetRow("Times", value: "\(model.moveSeconds) s, rest \(model.restSeconds) s")
                        }
                        .accessibilityHint("Opens the move and rest times")
                        NavigationLink {
                            LimitationsSettings()
                        } label: {
                            LabeledContent("Work around", value: model.limitations.isEmpty ? "Nothing" : model.limitations.map(\.title).sorted().joined(separator: ", "))
                        }
                        Button { showsVoice = true } label: {
                            sheetRow("Voice", value: model.coachLevel.title)
                        }
                        .accessibilityHint("Opens the voice settings")
                        Toggle("Start moves on their own", isOn: $model.autoContinue)
                    } header: {
                        Text("Workout")
                    } footer: {
                        Text(model.autoContinue
                             ? "Rests roll straight into the next move with a 3, 2, 1."
                             : "\(AppConfig.name) waits for you to tap Start before each move, then counts you in.")
                    }

                    Section {
                        WeekdayChips(days: $model.workoutDays)
                            .listRowInsets(EdgeInsets(top: Theme.Spacing.sm, leading: Theme.Spacing.md, bottom: Theme.Spacing.sm, trailing: Theme.Spacing.md))
                        Toggle("Reminders", isOn: $reminderOn)
                        if model.reminderOn {
                            DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        }
                    } header: {
                        Text("Workout days")
                    } footer: {
                        Text("Only workout days can cost a heart. Reminders come on these days.")
                    }

                    Section {
                        Toggle("Save to Apple Health", isOn: $healthOn)
                            .disabled(!HealthWriter.isAvailable)
                    } header: {
                        Text("Apple Health")
                    } footer: {
                        Text(HealthWriter.isAvailable
                             ? "Saves each finished workout with its length and an estimate of active energy. \(AppConfig.name) reads nothing from Health."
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
                            Button("See \(AppConfig.name) Pro", systemImage: "sparkles") { model.requestPro() }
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
                        Button("Delete workout history", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                    } footer: {
                        Text("Everything \(AppConfig.name) stores stays on this phone.")
                    }

                #if DEBUG
                    Section("Development") {
                        Toggle("Quick timers (5 s moves)", isOn: $model.quickTimers)
                        Button("Load sample data", systemImage: "tray.and.arrow.down") {
                            SampleData.load(into: context, model: model)
                            notice = Notice(title: "Sample data loaded", message: "About three weeks of workouts, with one missed day.")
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
            .background(Theme.background)
            .foregroundStyle(Theme.ink)
            .navigationTitle("Settings")
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .sheet(isPresented: $showsVoice) { VoiceSheet() }
            .sheet(isPresented: $showsTimes) { TimesSheet() }
            .noticeAlert($notice)
            .confirmationDialog("Delete all workout history?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete history", role: .destructive) { deleteHistory() }
            } message: {
                Text("Your streak, awards, calendar and totals start over. The workouts you made stay. Workouts already saved to Apple Health stay there.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    deleteHistory()
                    try? context.delete(model: OwnWorkout.self)
                    try? context.save()
                    store.resetMock()
                    model.reset()
                    Reminders.apply(model)
                }
            } message: {
                Text("Clears onboarding, the mock subscription and all workouts.")
            }
            .onAppear {
                reminderTime = ReminderClock.date(from: model.reminderMinutes)
                reminderOn = model.reminderOn
                healthOn = model.healthOn
            }
            .onChange(of: reminderTime) { _, value in
                model.reminderMinutes = ReminderClock.minutes(from: value)
                Reminders.apply(model)
            }
            .task(id: scenePhase) {
                if scenePhase == .active { await checkPermissions() }
            }
            .onChange(of: model.workoutDays) { _, _ in Reminders.apply(model) }
            .onChange(of: model.partner) { _, _ in Reminders.apply(model) }
            .onChange(of: model.name) { _, _ in Reminders.apply(model) }
            // The goal picks the plan, and a new plan starts today, as it does on Plans.
            .onChange(of: model.goal) { _, _ in model.planStart = Calendar.current.startOfDay(for: .now) }
            .onChange(of: reminderOn) { _, wantsOn in setReminders(wantsOn) }
            .onChange(of: healthOn) { _, wantsOn in setHealth(wantsOn) }
            .sensoryFeedback(.selection, trigger: model.partner)
            .sensoryFeedback(.selection, trigger: model.level)
        }
    }

    /// A row that opens a sheet, drawn like the rows that open a page.
    private func sheetRow(_ title: String, value: String) -> some View {
        LabeledContent(title) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(value)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(.rect)
    }

    private func setReminders(_ wantsOn: Bool) {
        guard wantsOn != model.reminderOn else { return }
        guard wantsOn else {
            model.reminderOn = false
            Reminders.apply(model)
            return
        }
        Task {
            if await Reminders.requestPermission() {
                model.reminderOn = true
                Reminders.apply(model)
            } else {
                reminderOn = false
                notice = Notice(title: "Notifications are off",
                                message: "Allow notifications for \(AppConfig.name) in the Settings app to get workout reminders.")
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
                notice = .healthIsOff
            }
        }
    }

    /// A permission can be taken back in the Settings app. Then the switch here goes off too, so it
    /// never promises a reminder or a saved workout that does not come.
    private func checkPermissions() async {
        if model.reminderOn, await !Reminders.isAllowed() {
            model.reminderOn = false
            reminderOn = false
            Reminders.apply(model)
        }
        if model.healthOn, !health.canSave {
            model.healthOn = false
            healthOn = false
        }
    }

    private func deleteHistory() {
        try? context.delete(model: WorkoutSession.self)
        try? context.delete(model: EarnedAward.self)
        try? context.save()
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }
}
