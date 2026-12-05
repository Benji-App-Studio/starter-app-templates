import StoreKit
import SwiftData
import SwiftUI

/// Family, your profile, subscription, settings, help and data. Keeps every base row: restore, manage,
/// terms, privacy, contact, rate, version, delete data, and the debug sample data and reset rows.
struct AccountView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @State private var editing: Baby?
    @State private var addsChild = false
    @State private var editsProfile = false
    @State private var showsManage = false
    @State private var showsPlans = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var notificationsOn: Bool?

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section("Family") {
                    ForEach(babies) { baby in
                        Button {
                            editing = baby
                        } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                Avatar(profile: .baby(baby), size: 36)
                                VStack(alignment: .leading) {
                                    Text(baby.name).foregroundStyle(Theme.ink)
                                    Text(Format.age(birth: baby.birthDate, isBorn: baby.isBorn))
                                        .font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                                }
                            }
                        }
                    }
                    Button("Add child", systemImage: "plus") { addsChild = true }
                    Button {
                        editsProfile = true
                    } label: {
                        LabeledContent("You", value: model.parentName.isEmpty ? model.relationship.title : "\(model.parentName) · \(model.relationship.title)")
                    }
                    Toggle("Track postpartum health", isOn: $model.tracksPostpartum)
                }

                Section("Subscription") {
                    LabeledContent("Status", value: statusText)
                    if !model.entitled {
                        if model.trialStartedAt != nil {
                            NavigationLink("Free trial details") { TrialDetailsView() }
                        }
                        Button("Subscribe", systemImage: "sparkles") { showsPlans = true }
                    }
                    Button {
                        Task { notice = await store.restore() }
                    } label: {
                        Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                }

                Section("Settings") {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("Volume", selection: $model.volumeUnit) {
                        ForEach(VolumeUnit.allCases) { Text($0.title).tag($0) }
                    }
                    NavigationLink("Reminders") { RemindersView() }
                    LabeledContent("Notifications", value: notificationsOn == true ? "On" : "Off")
                    if notificationsOn == false {
                        Button("Turn on in Settings", systemImage: "bell.badge") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                    }
                }

                Section("Help") {
                    Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                    Button("Rate \(AppConfig.name)", systemImage: "star") { requestReview() }
                    ShareLink(item: URL(string: "https://apps.apple.com")!, message: Text("I track feeds, sleep and diapers with \(AppConfig.name).")) {
                        Label("Share with friends", systemImage: "square.and.arrow.up")
                    }
                    Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }

                Section {
                    Button("Delete all data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                } footer: {
                    Text("Everything is stored only on this iPhone. Nothing is sent to a server.")
                }

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "tray.and.arrow.down") {
                        SampleData.load(into: context, model: model)
                        notice = Notice(title: "Sample data loaded", message: "Two weeks of feeds, sleep, diapers and more for a sample baby.")
                    }
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) { confirmsReset = true }
                }
                #endif
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .foregroundStyle(Theme.ink)
            .navigationTitle("Account")
            .sheet(item: $editing) { ChildEditor(baby: $0) }
            .sheet(isPresented: $addsChild) { ChildEditor(baby: nil) }
            .sheet(isPresented: $editsProfile) { ParentEditor() }
            .sheet(isPresented: $showsPlans) { PlansView() }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) { deleteAll(resetMock: false) }
            } message: {
                Text("Removes every baby, entry, photo and reminder from this iPhone and starts over. This can't be undone.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { deleteAll(resetMock: true) }
            } message: {
                Text("Clears all data, onboarding, the trial and the mock subscription.")
            }
            .task { notificationsOn = await Notifications.status() == .authorized }
        }
    }

    private var statusText: String {
        if model.entitled { return "Subscribed" }
        if model.isTrialActive { return "Free trial · \(model.trialDaysLeft) days left" }
        if model.trialStartedAt != nil { return "Trial ended · read-only" }
        return "No subscription"
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    private func deleteAll(resetMock: Bool) {
        try? context.delete(model: LogEntry.self)
        try? context.delete(model: Baby.self)
        try? context.delete(model: Reminder.self)
        try? context.save()
        Notifications.removeEverything()
        let entitled = model.entitled
        if resetMock { store.resetMock() }
        model.reset()
        // Deleting data never cancels a subscription; only the debug reset clears the mock purchase.
        if !resetMock { model.entitled = entitled }
    }
}
