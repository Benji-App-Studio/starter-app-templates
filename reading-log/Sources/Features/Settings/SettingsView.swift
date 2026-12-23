import StoreKit
import SwiftData
import SwiftUI

/// Settings: how sessions wrap up, appearance, subscription, about, data and, in debug builds,
/// Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(LibraryRouter.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Query private var books: [Book]
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var deletions = 0
    @State private var loads = 0

    var body: some View {
        @Bindable var model = model
        List {
            Section("Profile") {
                LabeledContent {
                    TextField("Your name", text: $model.name)
                        .multilineTextAlignment(.trailing)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                } label: {
                    Label("Name", systemImage: "person")
                }
            }

            Section("Reading settings") {
                Toggle(isOn: $model.usesDetailedWrapUp) {
                    Label("Use detailed session flow", systemImage: "list.bullet.rectangle")
                }
                Toggle(isOn: $model.showsShareAfterSession) {
                    Label("Show share screen after session", systemImage: "square.and.arrow.up")
                }
                .disabled(!model.usesDetailedWrapUp)
            }

            Section("Appearance") {
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                } label: {
                    Label("Theme", systemImage: "circle.lefthalf.filled")
                }
                Button { model.tab = .store } label: {
                    LabeledContent {
                        Text(model.palette.title).foregroundStyle(Theme.muted)
                    } label: {
                        Label("Colour look", systemImage: "paintpalette")
                    }
                }
            }

            Section("Subscription") {
                LabeledContent {
                    Text(model.entitled ? "PRO" : "Free").foregroundStyle(model.entitled ? Theme.forest : Theme.muted)
                } label: {
                    Label("Status", systemImage: "checkmark.seal")
                }
                if !model.entitled {
                    Button { model.presentPaywall() } label: {
                        Label("Upgrade to PRO", systemImage: "sparkles")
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
                    Button("Cancel", role: .cancel) {}
                    Button("Delete", role: .destructive) {
                        DataReset.deleteEverything(context: context, model: model, router: router)
                        deletions += 1
                    }
                } message: {
                    Text("Deletes every book, session, note and shelf, your cover photos, reminders, leaves and achievements. This cannot be undone.")
                }
            } header: {
                Text("Data")
            } footer: {
                Text("Everything is stored on this phone. Nothing is uploaded.")
            }

            #if DEBUG
            Section("Development") {
                Button {
                    SampleData.load(into: context, model: model)
                    loads += 1
                } label: {
                    Label("Load sample data", systemImage: "books.vertical")
                }
                LabeledContent {
                    Text("\(books.count) book\(books.count == 1 ? "" : "s"), \(CoverStore.count) cover photo\(CoverStore.count == 1 ? "" : "s")").monospacedDigit()
                } label: {
                    Label("Stored", systemImage: "internaldrive")
                }
                Button(role: .destructive) { confirmsReset = true } label: {
                    Label("Reset app", systemImage: "arrow.counterclockwise")
                }
                .alert("Reset app?", isPresented: $confirmsReset) {
                    Button("Cancel", role: .cancel) {}
                    Button("Reset", role: .destructive) {
                        store.resetMock()
                        model.reset()
                    }
                } message: {
                    Text("Clears onboarding, goals and the mock subscription. Your books stay.")
                }
            }
            #endif
        }
        .font(Theme.Typeface.body)
        .tint(Theme.accent)
        .foregroundStyle(Theme.ink)
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: deletions)
        .sensoryFeedback(.success, trigger: loads)
        .sensoryFeedback(.impact(weight: .light), trigger: model.usesDetailedWrapUp)
        .sensoryFeedback(.impact(weight: .light), trigger: model.showsShareAfterSession)
        .sensoryFeedback(.selection, trigger: model.appearance)
    }
}
