import StoreKit
import SwiftData
import SwiftUI

/// Night settings first, then the rows every template keeps: Theme, Status, Restore, Manage
/// subscription, Terms, Privacy, Rate, Contact, Version.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Mixer.self) private var mixer
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var showsManage = false
    @State private var showsTimer = false
    @State private var notice: Notice?
    @State private var confirmsClear = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Button(action: { showsTimer = true }) {
                    SettingsValueRow(title: "Default sleep timer", detail: "What every new mix starts with", value: NightFormat.timer(model.timerMinutes))
                }
                Button(action: model.cycleFade) {
                    SettingsValueRow(title: "Fade-out", detail: "How gently the mix goes quiet", value: NightFormat.fade(model.fadeSeconds))
                }
                .sensoryFeedback(.selection, trigger: model.fadeSeconds)
                Button("Clear saved mixes and nights", systemImage: "trash", role: .destructive) {
                    confirmsClear = true
                }
                .confirmationDialog("Clear saved mixes and nights?", isPresented: $confirmsClear, titleVisibility: .visible) {
                    Button("Clear", role: .destructive, action: clearData)
                } message: {
                    Text("The sound library stays. This cannot be undone.")
                }
            } header: {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ScreenTitle(title: "Settings")
                    Text("Nights")
                }
                .textCase(nil)
            }
            .listRowBackground(Theme.surface)

            Section("Appearance") {
                Picker("Theme", selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                }
            }
            .listRowBackground(Theme.surface)

            Section("Subscription") {
                LabeledContent("Status", value: model.entitled ? "Active" : "Not subscribed")
                Button(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise") {
                    Task { notice = await store.restore() }
                }
                .disabled(store.isWorking)
                Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
            }
            .listRowBackground(Theme.surface)

            Section("About") {
                Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                Button("Rate the app", systemImage: "star") { requestReview() }
                Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
            }
            .listRowBackground(Theme.surface)

            #if DEBUG
            Section("Development") {
                Button("Load sample data", systemImage: "tray.and.arrow.down", action: loadSampleData)
                Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                    confirmsReset = true
                }
                .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                    Button("Reset", role: .destructive, action: resetApp)
                } message: {
                    Text("Clears onboarding and the mock subscription. Saved mixes and nights stay.")
                }
            }
            .listRowBackground(Theme.surface)
            #endif
        }
        .foregroundStyle(Theme.ink)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sheet(isPresented: $showsTimer) {
            TimerSheet(target: .standard, initialMinutes: model.timerMinutes)
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.termsURL
    }

    private func clearData() {
        do {
            try context.delete(model: SavedMix.self)
            try context.delete(model: NightSession.self)
            try context.save()
        } catch {
            notice = Notice(title: "Could not clear", message: "Your saved mixes and nights are still there. Try again.")
        }
    }

    #if DEBUG
    private func loadSampleData() {
        do {
            try SampleData.load(into: context)
            notice = Notice(title: "Sample data loaded", message: "Three saved mixes and ten nights are in the log.")
        } catch {
            notice = Notice(title: "Could not load sample data", message: error.localizedDescription)
        }
    }

    private func resetApp() {
        mixer.clear()
        store.resetMock()
        model.reset()
    }
    #endif
}
