import StoreKit
import SwiftData
import SwiftUI

/// Profile & Settings, opened from the avatar on every tab. Your name and goals, Premium, your
/// practice (challenges, reminders, streaks, bookmarks), then the rows every template keeps:
/// appearance, subscription, about, delete data, and the debug tools.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dismiss) private var dismiss
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var toast: Toast?

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: Theme.Spacing.md) {
                        Text(initial)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.accent)
                            .frame(width: 60, height: 60)
                            .background(Theme.accentSoft, in: .circle)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            TextField("Your name", text: $model.name)
                                .font(Theme.Typeface.title3)
                                .textContentType(.givenName)
                            Text(model.journalTitle)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.xxs)
                }

                Section {
                    if model.isPremium {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Premium is active")
                                    .font(Theme.Typeface.headline)
                                if let start = model.trialStart {
                                    Text("Trial started \(start.formatted(date: .abbreviated, time: .omitted))")
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.secondary)
                                }
                            }
                        } icon: {
                            Image(systemName: "crown.fill").foregroundStyle(Theme.flame)
                        }
                    } else {
                        Button { router.openPaywall() } label: {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Try Premium free")
                                        .font(Theme.Typeface.headline)
                                        .foregroundStyle(Theme.ink)
                                    Text("Every deck, challenge and as many boards as you like")
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.secondary)
                                }
                            } icon: {
                                Image(systemName: "crown").foregroundStyle(Theme.flame)
                            }
                        }
                    }
                }

                Section("Your practice") {
                    NavigationLink { ChallengesView() } label: { Label("Challenges", systemImage: "trophy") }
                    NavigationLink { RemindersView() } label: { Label("Reminders", systemImage: "bell") }
                    NavigationLink { StreaksView() } label: { Label("My Streaks", systemImage: "flame") }
                    NavigationLink { BookmarksView() } label: { Label("Bookmarks", systemImage: "bookmark") }
                    NavigationLink { GoalsView() } label: {
                        LabeledContent {
                            Text(model.focuses.isEmpty ? "None yet" : model.focuses.map(\.title).joined(separator: ", "))
                                .lineLimit(1)
                        } label: {
                            Label("My goals", systemImage: "target")
                        }
                    }
                }

                Section("Appearance") {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                }

                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Active" : "Free plan")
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

                Section {
                    Button("Delete all data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                } footer: {
                    Text("Everything stays on this phone. Nothing is uploaded or synced.")
                }

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "tray.and.arrow.down") {
                        SampleData.load(in: context, model: model)
                        toast = Toast(symbol: "checkmark.circle", message: "Sample data loaded")
                    }
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                        confirmsReset = true
                    }
                }
                #endif
            }
            .foregroundStyle(Theme.ink)
            .scrollContentBackground(.hidden)
            .background(Backdrop())
            .navigationTitle("Profile & Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .toast($toast)
            .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) {
                    DataReset.deleteAll(in: context)
                    toast = Toast(symbol: "trash", message: "All entries, folders and boards deleted")
                }
            } message: {
                Text("Your entries, photos, folders, recordings, bookmarks, boards and challenges are removed from this phone. This cannot be undone.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    store.resetMock()
                    Reminders.cancelAll()
                    router.showsProfile = false
                    router.tab = .journal
                    model.reset()
                }
            } message: {
                Text("Clears onboarding, your answers and the mock subscription. Your entries stay.")
            }
        }
    }

    private var initial: String {
        model.name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "☺︎"
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }
}
