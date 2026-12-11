import StoreKit
import SwiftData
import SwiftUI

/// Rows every template keeps: Theme, Status, Restore, Manage subscription, Terms, Privacy,
/// Rate, Contact, Version. A niche adds its own rows above these.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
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

                #if DEBUG
                Section("Development") {
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                        confirmsReset = true
                    }
                }
                #endif
            }
            .foregroundStyle(Theme.ink)
            .navigationTitle("Settings")
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    store.resetMock()
                    model.reset()
                }
            } message: {
                Text("Clears onboarding and the mock subscription. Your entries stay.")
            }
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }
}
