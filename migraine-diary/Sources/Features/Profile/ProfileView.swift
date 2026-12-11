import StoreKit
import SwiftData
import SwiftUI

/// Profile and settings: name, Plus, the doctor report, what you track, reminders, theme, about,
/// delete data and, in debug builds, Load sample data, Fast reminders and Reset app.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    @State private var name = ""
    @State private var showsManage = false
    @State private var exporting = false
    @State private var notice: Notice?
    @State private var confirmsDeleteData = false
    @State private var confirmsResetApp = false
    @State private var fastReminders = Reminders.fastMode
    @State private var resets = 0
    @State private var loads = 0

    var body: some View {
        @Bindable var model = model
        List {
            Section {
                TextField("Your name (shown on reports)", text: $name)
                    .textContentType(.name)
                    .submitLabel(.done)
            } header: {
                Text("Profile")
            }

            Section("Hushday Plus") {
                LabeledContent {
                    Text(model.entitled ? "Active" : "Free")
                        .foregroundStyle(model.entitled ? Theme.positive : Theme.muted)
                } label: {
                    Label("Status", systemImage: "checkmark.seal")
                }
                if !model.entitled {
                    Button { model.showUpgrade() } label: {
                        Label("Try Plus free for 7 days", systemImage: "sparkles")
                    }
                }
                Button { Task { notice = await store.restore() } } label: {
                    Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                }
                .disabled(store.isWorking)
                Button { showsManage = true } label: {
                    Label("Manage subscription", systemImage: "creditcard")
                }
            }

            Section("Your diary") {
                Button { exporting = true } label: {
                    Label("Report for your doctor", systemImage: "doc.text")
                }
                NavigationLink {
                    RecordScreensView()
                } label: {
                    Label("Recording screens", systemImage: "slider.horizontal.3")
                }
                ForEach(ItemKind.allCases, id: \.self) { kind in
                    ItemListRow(kind: kind)
                }
                Picker(selection: $model.region) {
                    ForEach(Region.allCases) { Text($0.title).tag($0) }
                } label: {
                    Label("Region", systemImage: "globe")
                }
            }

            Section {
                NavigationLink {
                    RemindersView()
                } label: {
                    Label("Reminders", systemImage: "bell")
                }
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                } label: {
                    Label("Theme", systemImage: "circle.lefthalf.filled")
                }
            } header: {
                Text("Preferences")
            }

            Section("About") {
                Button { openURL(AppConfig.termsURL) } label: { Label("Terms of use", systemImage: "doc.plaintext") }
                Button { openURL(AppConfig.privacyURL) } label: { Label("Privacy policy", systemImage: "hand.raised") }
                Button { requestReview() } label: { Label("Rate the app", systemImage: "star") }
                Button { openURL(contactURL) } label: { Label("Contact us", systemImage: "envelope") }
                LabeledContent {
                    Text("\(AppConfig.version) (\(AppConfig.build))").monospacedDigit()
                } label: {
                    Label("Version", systemImage: "info.circle")
                }
            }

            Section {
                Button(role: .destructive) { confirmsDeleteData = true } label: {
                    Label("Delete all data", systemImage: "trash")
                }
                .confirmationDialog("Delete all data?", isPresented: $confirmsDeleteData, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: deleteData)
                } message: {
                    Text("Deletes every record and your custom list items, and turns reminders off. This cannot be undone.")
                }
            } header: {
                Text("Data")
            } footer: {
                Text("Your records stay on this iPhone. Nothing is uploaded, and there is no account. \(AppConfig.name) is a personal diary, not a medical device; it does not diagnose or advise on treatment.")
            }

            #if DEBUG
            Section("Development") {
                Button {
                    SampleData.load(into: context, region: model.region)
                    loads += 1
                    notice = Notice(title: "Sample data loaded",
                                    message: "\(SampleData.recordCount) example records replaced what was here.")
                } label: {
                    Label("Load sample data", systemImage: "chart.bar")
                }
                Toggle(isOn: $fastReminders) {
                    Label("Fast reminders (1 min)", systemImage: "hare")
                }
                Button(role: .destructive) { confirmsResetApp = true } label: {
                    Label("Reset app", systemImage: "arrow.counterclockwise")
                }
                .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                    Button("Reset", role: .destructive, action: resetApp)
                } message: {
                    Text("Clears onboarding, your answers, settings and the mock subscription. Records stay.")
                }
            }
            #endif
        }
        .font(Theme.Typeface.body)
        .tint(Theme.accent)
        .foregroundStyle(Theme.ink)
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, Theme.Size.tabBar + Theme.Spacing.xl, for: .scrollContent)
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .sheet(isPresented: $exporting) { ExportSheet() }
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: resets)
        .sensoryFeedback(.success, trigger: loads)
        .onAppear { name = model.profileName }
        .onChange(of: name) { _, value in model.profileName = value }
        .onChange(of: fastReminders) { _, on in Reminders.fastMode = on }
        .onChange(of: model.region) { _, region in ItemCatalog.applyRegion(region, in: context) }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.privacyURL
    }

    private func deleteData() {
        DataReset.deleteAll(in: context)
        ItemCatalog.seedIfNeeded(in: context, region: model.region)
        model.reminders.dailyOn = false
        model.madeReport = false
        Reminders.cancelAll()
        resets += 1
    }

    private func resetApp() {
        store.resetMock()
        Reminders.cancelAll()
        model.reset()
    }
}
