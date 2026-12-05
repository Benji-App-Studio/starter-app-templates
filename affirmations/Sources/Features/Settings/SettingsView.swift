import StoreKit
import SwiftData
import SwiftUI

/// General settings, pushed from Profile: Premium, the personal details that shape the feed,
/// support, legal, data, and in debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var showsManage = false
    @State private var showsPaywall = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var deletions = 0
    @State private var copiedVersion = false

    private let shareText = "I've been reading a few kind lines a day with \(AppConfig.name)."

    var body: some View {
        @Bindable var model = model
        List {
            Section("Premium") {
                LabeledContent {
                    Text(model.entitled ? "Premium" : "Free").foregroundStyle(model.entitled ? Theme.success : Theme.muted)
                } label: {
                    Label("Status", systemImage: "checkmark.seal")
                }
                if !model.entitled {
                    Button { showsPaywall = true } label: { Label("Try Premium", systemImage: "sparkles") }
                }
                Button { Task { notice = await store.restore() } } label: {
                    Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                }
                .disabled(store.isWorking)
                Button { showsManage = true } label: { Label("Manage subscription", systemImage: "creditcard") }
            }

            Section("Make it yours") {
                NavigationLink { VoiceView() } label: { Label("Voice", systemImage: "waveform") }
                NavigationLink { ContentPreferencesView() } label: { Label("Content preferences", systemImage: "line.3.horizontal.decrease") }
                NavigationLink { MutedContentView() } label: { Label("Muted content", systemImage: "speaker.slash") }
                NavigationLink { GenderView() } label: { Label("Gender identity", systemImage: "person.2") }
                NavigationLink { NameView() } label: {
                    LabeledContent {
                        Text(model.profile.hasName ? model.profile.trimmedName : "Not set").foregroundStyle(Theme.muted)
                    } label: {
                        Label("Name", systemImage: "person")
                    }
                }
                NavigationLink { GoalsView() } label: { Label("Goals", systemImage: "scope") }
                NavigationLink { StreakSettingsView() } label: { Label("Streak", systemImage: "flame") }
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                } label: {
                    Label("Appearance", systemImage: "circle.lefthalf.filled")
                }
            }

            Section("Support us") {
                ShareLink(item: shareText) { Label("Share \(AppConfig.name)", systemImage: "square.and.arrow.up") }
                Button { requestReview() } label: { Label("Leave us a review", systemImage: "star") }
            }

            Section("Help") {
                Button { if let url = AppConfig.contactURL { openURL(url) } } label: { Label("Contact us", systemImage: "envelope") }
            }

            Section {
                Button { openURL(AppConfig.privacyURL) } label: { Label("Privacy policy", systemImage: "hand.raised") }
                Button { openURL(AppConfig.termsURL) } label: { Label("Terms of use", systemImage: "doc.text") }
                Button(action: copyVersion) {
                    LabeledContent {
                        Text(copiedVersion ? "Copied" : "\(AppConfig.version) (\(AppConfig.build))")
                            .monospacedDigit()
                            .foregroundStyle(Theme.muted)
                            .contentTransition(.opacity)
                    } label: {
                        Label("Version", systemImage: "info.circle")
                    }
                }
                .accessibilityHint("Copies the version")
            } header: {
                Text("Other")
            }

            Section("Data") {
                Button(role: .destructive) { confirmsDelete = true } label: {
                    Label("Delete all data", systemImage: "trash")
                        .foregroundStyle(Theme.danger)
                }
                .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: deleteData)
                } message: {
                    Text("Deletes your favorites, own affirmations, collections, history, streak, custom themes, muted words and reminders. Your onboarding answers stay. This cannot be undone.")
                }
            }

            #if DEBUG
            Section("Development") {
                Button {
                    SampleData.load(into: context, settings: settings, profile: model.profile)
                    notice = Notice(title: "Sample data loaded", message: "Favorites, your own lines, collections, history and a six-day streak were added.")
                } label: {
                    Label("Load sample data", systemImage: "tray.and.arrow.down")
                }
                Button(role: .destructive) { confirmsReset = true } label: {
                    Label("Reset app", systemImage: "arrow.counterclockwise")
                        .foregroundStyle(Theme.danger)
                }
                .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                    Button("Reset", role: .destructive, action: resetApp)
                } message: {
                    Text("Clears onboarding, the first-session moments and the mock subscription. Saved affirmations stay.")
                }
            }
            #endif
        }
        .profileList()
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .paywallSheet(isPresented: $showsPaywall)
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: deletions)
        .sensoryFeedback(.selection, trigger: model.appearance)
    }

    private func copyVersion() {
        UIPasteboard.general.string = "\(AppConfig.name) \(AppConfig.version) (\(AppConfig.build))"
        withAnimation(Motion.quick) { copiedVersion = true }
        Task {
            try? await Task.sleep(for: Motion.bannerHold)
            withAnimation(Motion.quick) { copiedVersion = false }
        }
    }

    private func deleteData() {
        DataActions.deleteAll(context: context, settings: settings)
        deletions += 1
    }

    private func resetApp() {
        store.resetMock()
        DataActions.resetFirstSession(settings: settings)
        model.reset()
    }
}
