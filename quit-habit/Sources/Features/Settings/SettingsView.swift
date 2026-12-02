import StoreKit
import SwiftData
import SwiftUI

/// The habit and its rates, then the rows every template keeps: Theme, Status, Restore, Manage
/// subscription, Terms, Privacy, Rate, Contact, Version, plus Data and, in debug builds, Development.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var sheet: SettingsSheet?
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsClear = false
    @State private var confirmsReset = false
    @State private var loadedSample = 0

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                HabitSettingsSection(onPick: open)

                Section("Appearance") {
                    Picker(selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    } label: {
                        Label("Theme", systemImage: "circle.lefthalf.filled")
                    }
                }
                .listRowBackground(Theme.surface)

                Section("Subscription") {
                    LabeledContent {
                        Text(model.entitled ? "Active" : "Not subscribed")
                            .foregroundStyle(model.entitled ? Theme.accentInk : Theme.secondary)
                    } label: {
                        Label("Status", systemImage: "checkmark.seal")
                    }
                    Button(action: restore) {
                        Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard", action: manage)
                }
                .listRowBackground(Theme.surface)

                Section("About") {
                    Button("Terms of use", systemImage: "doc.text", action: openTerms)
                    Button("Privacy policy", systemImage: "hand.raised", action: openPrivacy)
                    Button("Rate the app", systemImage: "star", action: rate)
                    Button("Contact us", systemImage: "envelope", action: contact)
                    LabeledContent {
                        Text("\(AppConfig.version) (\(AppConfig.build))")
                    } label: {
                        Label("Version", systemImage: "info.circle")
                    }
                }
                .listRowBackground(Theme.surface)

                Section("Data") {
                    Button("Delete counter data", systemImage: "trash", role: .destructive, action: askClear)
                        .foregroundStyle(Theme.danger)
                        .confirmationDialog("Delete counter data?", isPresented: $confirmsClear, titleVisibility: .visible) {
                            Button("Delete", role: .destructive, action: clearData)
                        } message: {
                            Text("Every attempt and craving is removed, along with History and the running counter. This cannot be undone. Your settings stay.")
                        }
                }
                .listRowBackground(Theme.surface)

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "square.stack.3d.up", action: loadSample)
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive, action: askReset)
                        .foregroundStyle(Theme.danger)
                        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                            Button("Reset", role: .destructive, action: resetApp)
                        } message: {
                            Text("Clears onboarding, the counter and the mock subscription.")
                        }
                }
                .listRowBackground(Theme.surface)
                #endif
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .tint(Theme.accent)
            .textCase(nil)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
            .sheet(item: $sheet) { sheet in
                SettingsPicker(sheet: sheet)
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .sensoryFeedback(.success, trigger: loadedSample)
        }
    }

    private func open(_ sheet: SettingsSheet) {
        self.sheet = sheet
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func manage() {
        showsManage = true
    }

    private func openTerms() {
        openURL(AppConfig.termsURL)
    }

    private func openPrivacy() {
        openURL(AppConfig.privacyURL)
    }

    private func rate() {
        requestReview()
    }

    private func contact() {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") {
            openURL(url)
        }
    }

    private func askClear() {
        confirmsClear = true
    }

    private func clearData() {
        do {
            try CounterStore.clearAll(in: context)
        } catch {
            notice = Notice(title: "Nothing was deleted", message: CounterStore.saveFailedMessage)
        }
    }

    private func loadSample() {
        do {
            try CounterStore.loadSample(profile: model.profile, in: context)
            loadedSample += 1
        } catch {
            notice = Notice(title: "Sample data did not load", message: CounterStore.saveFailedMessage)
        }
    }

    private func askReset() {
        confirmsReset = true
    }

    private func resetApp() {
        try? CounterStore.clearAll(in: context)
        store.resetMock()
        model.reset()
    }
}
