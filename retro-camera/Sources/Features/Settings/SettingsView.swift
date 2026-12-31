import StoreKit
import SwiftData
import SwiftUI

/// Rows every template keeps (Theme, Status, Restore, Manage, Terms, Privacy, Rate, Contact,
/// Version), plus Grainbox's own: Pro, Delete my data and, in development, sample data and the
/// camera state picker.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dismiss) private var dismiss
    @Query private var items: [RollItem]
    @Query private var mixes: [Mix]
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var isLoadingSamples = false
    @AppStorage(CameraAccess.debugKey) private var forcedCamera = ""

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Group {
                    Section("Appearance") {
                        Picker("Theme", selection: $model.appearance) {
                            ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                        }
                    }

                    Section("Subscription") {
                        LabeledContent("Status", value: model.entitled ? "Pro" : "Free")
                        if !model.entitled {
                            Button("See Pro", systemImage: "sparkles") {
                                dismiss()
                                // Present after this sheet has gone, or the second sheet is dropped.
                                Task {
                                    try? await Task.sleep(for: Motion.betweenSheets)
                                    studio.paywallShown = true
                                }
                            }
                        }
                        Button {
                            Task { notice = await store.restore() }
                        } label: {
                            Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                        }
                        .disabled(store.isWorking)
                        Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                    }

                    Section {
                        LabeledContent("Prints and collages", value: "\(items.count)")
                        LabeledContent("Mixes", value: "\(mixes.count)")
                        Button("Delete my data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                            .disabled(items.isEmpty && mixes.isEmpty && model.favoriteFilms.isEmpty)
                            .confirmationDialog("Delete all your data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                                Button("Delete everything", role: .destructive, action: deleteAll)
                            } message: {
                                Text("Removes every print, collage and mix from \(AppConfig.name). This cannot be undone. Photos you saved to the Photos app stay there.")
                            }
                    } header: {
                        Text("Your data")
                    } footer: {
                        Text("Everything stays on this phone. Deleting never touches photos you saved to Photos.")
                    }

                    Section("About") {
                        Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                        Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                        Button("Rate the app", systemImage: "star") { requestReview() }
                        Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                        LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                    }

                    #if DEBUG
                    Section {
                        Button(isLoadingSamples ? "Developing samples…" : "Load sample data", systemImage: "photo.stack") {
                            loadSamples()
                        }
                        .disabled(isLoadingSamples)
                        Picker("Camera", selection: $forcedCamera) {
                            Text("Real device").tag("")
                            ForEach(CameraAccess.allCases) { Text($0.title).tag($0.rawValue) }
                        }
                        Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                            confirmsReset = true
                        }
                        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                            Button("Reset", role: .destructive) {
                                dismiss()  // so onboarding is not left behind the Settings sheet
                                store.resetMock()
                                model.reset()
                            }
                        } message: {
                            Text("Clears onboarding and the mock subscription. Your prints stay.")
                        }
                    } header: {
                        Text("Development")
                    } footer: {
                        Text("Only in debug builds. Camera forces what the camera tab shows.")
                    }
                    #endif
                }
                .listRowBackground(Theme.surface)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .foregroundStyle(Theme.ink)
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    private func deleteAll() {
        do {
            try DataEraser.eraseAll(in: context, model: model)
            notice = Notice(title: "Data deleted", message: "Your roll and mixes are empty.")
        } catch {
            notice = Notice(title: "Could not delete", message: "Try again.")
        }
    }

    #if DEBUG
    private func loadSamples() {
        isLoadingSamples = true
        Task {
            defer { isLoadingSamples = false }
            do {
                try await SampleData.load(into: context)
            } catch {
                notice = Notice(title: "Samples failed", message: error.localizedDescription)
            }
        }
    }
    #endif
}
