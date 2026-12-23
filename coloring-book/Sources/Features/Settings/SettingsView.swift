import StoreKit
import SwiftData
import SwiftUI

/// Opened from the "…" on Home and My Work. Create, options, the rows every template keeps
/// (Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version), deleting
/// what is stored on the device, and the development rows in debug builds.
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
    @State private var showsImport = false
    @State private var showsDiscover = false
    @State private var isLoadingSamples = false
    @State private var deletions = 0
    @State private var canvas: CanvasRequest?

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section("Profile") {
                    TextField("Your name", text: $model.profileName)
                        .textInputAutocapitalization(.words)
                }

                Section("Create") {
                    Button("Blank canvas", systemImage: "square") {
                        canvas = CanvasRequest(source: .blank)
                    }
                    Button("Import image", systemImage: "photo") { showsImport = true }
                }

                Section("Options") {
                    NavigationLink {
                        RemindersView()
                    } label: {
                        LabeledContent("Reminders to color", value: model.remindersOn ? "On" : "Off")
                    }
                    NavigationLink {
                        AppearanceView()
                    } label: {
                        LabeledContent("Theme", value: model.appearance.title)
                    }
                }

                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Active" : "Not subscribed")
                    if !model.entitled {
                        Button("See the trial options", systemImage: "sparkles") { showsPaywall = true }
                    }
                    Button {
                        Task { notice = await store.restore() }
                    } label: {
                        Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                }

                Section("Support and info") {
                    Button("Tutorials", systemImage: "lightbulb") { showsDiscover = true }
                    Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                    Button("Rate the app", systemImage: "star") { requestReview() }
                    Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }

                Section {
                    Button("Delete my data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                } footer: {
                    Text("Removes your saved works, your palettes, favorites and name from this device. Nothing is stored anywhere else.")
                }

                #if DEBUG
                Section("Development") {
                    Button {
                        loadSamples()
                    } label: {
                        Label(isLoadingSamples ? "Coloring sample pieces…" : "Load sample data", systemImage: "tray.and.arrow.down")
                    }
                    .disabled(isLoadingSamples)
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                        confirmsReset = true
                    }
                }
                #endif
            }
            .foregroundStyle(Theme.ink)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .sensoryFeedback(.warning, trigger: deletions)
            .sheet(isPresented: $showsImport) { ImportSheet() }
            .sheet(isPresented: $showsDiscover) { DiscoverSheet() }
            .paywallCover($showsPaywall)
            // Settings closes with the canvas, so a new piece lands back on the tab it came from.
            .canvasCover($canvas) { dismiss() }
            .confirmationDialog("Delete your data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive, action: deleteData)
            } message: {
                Text("Your saved works, palettes, favorites and name are removed from this device. This cannot be undone.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    store.resetMock()
                    model.reset()
                }
            } message: {
                Text("Clears onboarding and the mock subscription. Your saved works stay.")
            }
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    private func deleteData() {
        do {
            try context.delete(model: Artwork.self)
            try context.delete(model: CustomPalette.self)
            try context.save()
            WorkStore.deleteAll()
            ReminderScheduler.cancelColoring()
            model.clearPersonalData()
            deletions += 1
            notice = Notice(title: "Data deleted", message: "Your works, palettes and favorites are gone from this device.")
        } catch {
            notice = Notice(title: "Could not delete", message: "Your data is still here. Try again.")
        }
    }

    private func loadSamples() {
        isLoadingSamples = true
        Task {
            defer { isLoadingSamples = false }
            do {
                let made = try await SampleData.load(into: context)
                model.favorites.formUnion(SampleData.favorites)
                SampleData.recentColors.reversed().forEach(model.remember)
                if model.profileName.isEmpty { model.profileName = SampleData.profileName }
                notice = Notice(title: "Sample data loaded", message: "\(made) colored pieces, a palette and four favorites are in.")
            } catch {
                notice = Notice(title: "Could not load sample data", message: error.localizedDescription)
            }
        }
    }
}
