import StoreKit
import SwiftData
import SwiftUI

/// Settings, pushed from Me: appearance, subscription, about, delete all data, and in debug
/// builds sample data, the camera state used for testing, and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @AppStorage(CameraAccess.debugKey) private var forcedCamera = ""
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var deletions = 0
    @State private var loads = 0

    var body: some View {
        @Bindable var model = model
        List {
            Section("Appearance") {
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                } label: {
                    Label("Theme", systemImage: "circle.lefthalf.filled")
                }
            }

            Section("Subscription") {
                LabeledContent {
                    Text(model.entitled ? "PRO" : "Free").foregroundStyle(model.entitled ? Theme.sage : Theme.muted)
                } label: {
                    Label("Status", systemImage: "checkmark.seal")
                }
                if !model.entitled {
                    Button { model.presentPaywall() } label: { Label("Upgrade to PRO", systemImage: "sparkles") }
                }
                Button { Task { notice = await store.restore() } } label: {
                    Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                }
                .disabled(store.isWorking)
                Button { showsManage = true } label: { Label("Manage subscription", systemImage: "creditcard") }
            }

            Section("About") {
                Button { openURL(AppConfig.termsURL) } label: { Label("Terms of use", systemImage: "doc.text") }
                Button { openURL(AppConfig.privacyURL) } label: { Label("Privacy policy", systemImage: "hand.raised") }
                Button { requestReview() } label: { Label("Rate the app", systemImage: "star") }
                Button { if let url = AppConfig.contactURL { openURL(url) } } label: { Label("Contact us", systemImage: "envelope") }
                LabeledContent {
                    Text("\(AppConfig.version) (\(AppConfig.build))").monospacedDigit()
                } label: {
                    Label("Version", systemImage: "info.circle")
                }
            }

            Section {
                Button(role: .destructive) { confirmsDelete = true } label: {
                    Label("Delete all data", systemImage: "trash")
                }
                .alert("Delete all data?", isPresented: $confirmsDelete) {
                    Button("Delete", role: .destructive, action: deleteData)
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("Deletes every routine, diary entry, point and progress photo, and turns the reminder off. This cannot be undone.")
                }
            } header: {
                Text("Data")
            } footer: {
                Text("Everything is stored on this device only.")
            }

            #if DEBUG
            Section("Development") {
                Button {
                    SampleData.load(into: context)
                    loads += 1
                    notice = Notice(title: "Sample data loaded", message: "Ten days of routines, diary entries, points and three photos were added.")
                } label: {
                    Label("Load sample data", systemImage: "chart.bar")
                }
                Picker(selection: $forcedCamera) {
                    Text("Real").tag("")
                    ForEach(CameraAccess.allCases) { Text($0.title).tag($0.rawValue) }
                } label: {
                    Label("Camera state", systemImage: "camera")
                }
                Button(role: .destructive) { confirmsReset = true } label: {
                    Label("Reset app", systemImage: "arrow.counterclockwise")
                }
                .alert("Reset app?", isPresented: $confirmsReset) {
                    Button("Reset", role: .destructive, action: resetApp)
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("Clears onboarding and the mock subscription. Your data stays.")
                }
            }
            #endif
        }
        .font(Theme.Typeface.body)
        .tint(Theme.accent)
        .foregroundStyle(Theme.ink)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: deletions)
        .sensoryFeedback(.success, trigger: loads)
    }

    private func deleteData() {
        Journal.deleteAll(in: context)
        Reminders.cancel()
        model.clearPersonalData()
        deletions += 1
    }

    private func resetApp() {
        store.resetMock()
        Reminders.cancel()
        model.reset()
    }
}
