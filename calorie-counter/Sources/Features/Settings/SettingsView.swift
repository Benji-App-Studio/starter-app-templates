import StoreKit
import SwiftData
import SwiftUI

/// Settings from the Profile gear: goals and diary, appearance, subscription, help and legal, and
/// deleting data. Debug builds add sample data and a full reset.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.modelContext) private var context
    @State private var notice: Notice?
    @State private var showsManage = false
    @State private var showsDiary = false
    @State private var showsUpsell = false
    @State private var confirmsDelete = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section("My profile") {
                    NavigationLink("My goals") { GoalsView() }
                    Button("Diary settings") { showsDiary = true }
                    Picker("Appearance", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                }
                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Premium" : "Free")
                    if !model.entitled {
                        Button("Unlock Premium") { showsUpsell = true }
                    }
                    Button(store.isWorking ? "Restoring…" : "Restore purchase") {
                        Task { notice = await store.restore() }
                    }
                    .disabled(store.isWorking)
                    Button("Manage subscription") { showsManage = true }
                }
                Section("Other") {
                    Button("Contact us") { openURL(AppConfig.contactURL) }
                    Button("Rate \(AppConfig.name)") { requestReview() }
                    ShareLink(item: "I'm tracking my meals with \(AppConfig.name). Join me!") { Text("Invite friends") }
                    Button("Terms of use") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy") { openURL(AppConfig.privacyURL) }
                }
                Section {
                    Button("Delete all my data", role: .destructive) { confirmsDelete = true }
                } footer: {
                    Text("Version \(AppConfig.version) (\(AppConfig.build))")
                }
                #if DEBUG
                Section("Development") {
                    Button("Load sample data") { loadSample() }
                    Button("Reset to first launch", role: .destructive) {
                        try? SampleData.deleteAll(in: context)
                        store.resetMock()
                        model.reset()
                        dismiss()
                    }
                }
                #endif
            }
            .tint(Theme.ink)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .sheet(isPresented: $showsDiary) { DiarySettingsSheet() }
            .sheet(isPresented: $showsUpsell) { UpsellSheet() }
            .confirmationDialog("Delete all your data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) { deleteAll() }
            } message: {
                Text("Food, water, activity and weight entries are removed from this iPhone. This cannot be undone.")
            }
            .noticeAlert($notice)
        }
    }

    private func deleteAll() {
        do {
            try SampleData.deleteAll(in: context)
            notice = Notice(title: "Data deleted", message: "Your diary is empty again.")
        } catch {
            notice = Notice(title: "Could not delete", message: "Try again.")
        }
    }

    private func loadSample() {
        do {
            try SampleData.load(into: context)
            notice = Notice(title: "Sample data loaded", message: "Twelve days of meals, water, activities and weigh-ins.")
        } catch {
            notice = Notice(title: "Could not load sample data", message: "Try again.")
        }
    }
}
