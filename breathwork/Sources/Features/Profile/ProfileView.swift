import StoreKit
import SwiftData
import SwiftUI

/// Profile: the plan from onboarding, reminders, favourites, sound, Apple Health, appearance,
/// subscription, about, and data. No account: everything lives on this phone.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Query private var reminders: [Reminder]

    @State private var showSounds = false
    @State private var showsManage = false
    @State private var confirmsDelete = false
    @State private var confirmsSample = false
    @State private var confirmsReset = false
    @State private var notice: Notice?

    var body: some View {
        @Bindable var model = model
        @Bindable var profile = profile
        NavigationStack {
            Form {
                Section("Your plan") {
                    NavigationLink {
                        GoalsEditor()
                    } label: {
                        LabeledContent("Goals", value: profile.goals.isEmpty ? "None" : profile.goals.map(\.chip).joined(separator: ", "))
                    }
                    Picker("Breathing time", selection: $profile.dayTime) {
                        ForEach(DayTime.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("Minutes a day", selection: $profile.dailyMinutes) {
                        ForEach(Catalog.durations, id: \.self) { Text(Formats.minutes($0)).tag($0) }
                    }
                }

                Section("Practice") {
                    NavigationLink {
                        RemindersView()
                    } label: {
                        LabeledContent("Reminders", value: "\(reminders.filter(\.isOn).count) on")
                    }
                    NavigationLink {
                        FavoritesView()
                    } label: {
                        LabeledContent("Favorites", value: "\(profile.favorites.count)")
                    }
                    Button {
                        showSounds = true
                    } label: {
                        LabeledContent("Sound and feel", value: "\(profile.soundscape.title), \(profile.tone.title)")
                    }
                    .foregroundStyle(Theme.ink)
                }

                Section {
                    Toggle("Save mindful minutes", isOn: $profile.healthOn)
                } header: {
                    Text("Apple Health")
                } footer: {
                    Text("Optional. Writes each finished session to Apple Health as mindful minutes. Nothing is read, and nothing leaves this phone.")
                }

                Section("Appearance") {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                }

                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Active" : "Not subscribed")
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
                    Button("Delete all data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                } footer: {
                    Text("Removes sessions, Breath Scores, reminders and favorites from this phone. Apple Health is not touched.")
                }

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "wand.and.stars") { confirmsSample = true }
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                        confirmsReset = true
                    }
                }
                #endif
            }
            .scrollContentBackground(.hidden)
            .background(PageBackground())
            .navigationTitle("Profile")
            .sheet(isPresented: $showSounds) { SessionSoundSheet() }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .onChange(of: profile.healthOn) { _, on in
                guard on else { return }
                Task {
                    if !MindfulMinutes.isAvailable {
                        profile.healthOn = false
                        notice = Notice(title: "Apple Health unavailable", message: "This device does not have Apple Health.")
                    } else if !(await MindfulMinutes.requestAccess()) {
                        profile.healthOn = false
                    } else if !MindfulMinutes.canSave {
                        profile.healthOn = false
                        notice = Notice(
                            title: "Apple Health is off",
                            message: "Allow Ebbly to write Mindful Minutes in the Health app, then turn this on again."
                        )
                    }
                }
            }
            .onChange(of: profile.dayTime) { _, time in moveDailyReminder(to: time) }
            .sensoryFeedback(.selection, trigger: profile.dailyMinutes)
            .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
            .sensoryFeedback(.warning, trigger: confirmsReset) { _, new in new }
            .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) { deleteAll() }
            } message: {
                Text("This can't be undone.")
            }
            .confirmationDialog("Load sample data?", isPresented: $confirmsSample, titleVisibility: .visible) {
                Button("Add sample data") {
                    SampleData.load(into: context, profile: profile)
                    let list = (try? context.fetch(FetchDescriptor<Reminder>())) ?? []
                    Task { await Reminders.schedule(list) }
                }
            } message: {
                Text("Adds three weeks of sessions, three Breath Scores, two reminders and favorites.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { resetApp() }
            } message: {
                Text("Clears everything, the choices and the mock subscription, and starts again from onboarding.")
            }
        }
    }

    /// Keeps the first "daily breath" reminder at the time of day picked here.
    private func moveDailyReminder(to time: DayTime) {
        guard let daily = reminders.sorted(by: { $0.created < $1.created }).first(where: { $0.exerciseID == nil }) else { return }
        daily.hour = time.reminderTime.hour
        daily.minute = time.reminderTime.minute
        try? context.save()
        let list = reminders
        Task { await Reminders.schedule(list) }
    }

    private func deleteAll() {
        DataWipe.wipe(context, profile: profile)
        Task {
            await Reminders.clearAll()
            try? await Task.sleep(for: Motion.dismissDelay)
            notice = Notice(title: "Data deleted", message: "Sessions, scores, reminders and favorites are gone from this phone.")
        }
    }

    private func resetApp() {
        Task {
            try? await Task.sleep(for: Motion.dismissDelay)
            DataWipe.wipe(context, profile: profile)
            await Reminders.clearAll()
            store.resetMock()
            profile.reset()
            model.reset()
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.privacyURL
    }
}
