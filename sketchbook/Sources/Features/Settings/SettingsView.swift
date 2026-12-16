import StoreKit
import SwiftData
import SwiftUI

/// Profile, canvas and privacy options, then the rows every template keeps: Theme, Status,
/// Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version and Delete my data.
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
    @State private var toast: Toast?

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section {
                    NavigationLink { ProfileView() } label: { ProfileRow() }
                }

                Section("Drawing") {
                    NavigationLink { CanvasSettingsView() } label: {
                        Label("Canvas settings", systemImage: "scribble.variable")
                    }
                    NavigationLink { PrivateJournalsView() } label: {
                        LabeledContent {
                            if !model.entitled { ProBadge() }
                        } label: {
                            Label("Private journals", systemImage: "lock.fill")
                                // LabeledContent and Picker set their own label style; this keeps the disc.
                                .labelStyle(SettingsIconLabelStyle())
                        }
                    }
                    NavigationLink { RemindersView() } label: {
                        LabeledContent {
                            Text(model.remindersOn ? "On" : "Off")
                        } label: {
                            Label("Daily prompt reminder", systemImage: "bell.fill")
                                .labelStyle(SettingsIconLabelStyle())
                        }
                    }
                    NavigationLink { HowToView() } label: {
                        Label("How to use", systemImage: "questionmark")
                    }
                }

                Section("Appearance") {
                    Picker(selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    } label: {
                        Label("Theme", systemImage: "circle.lefthalf.filled")
                            .labelStyle(SettingsIconLabelStyle())
                    }
                }

                Section("Subscription") {
                    LabeledContent {
                        Text(model.entitled ? "Pro" : "Free")
                    } label: {
                        Label("Status", systemImage: "checkmark.seal.fill")
                            .labelStyle(SettingsIconLabelStyle())
                    }
                    if !model.entitled {
                        Button("See Pro plans", systemImage: "sparkles") { showsPaywall = true }
                    }
                    Button {
                        Task { notice = await store.restore() }
                    } label: {
                        Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard.fill") { showsManage = true }
                }

                Section("About") {
                    Button("Terms of use", systemImage: "doc.text.fill") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy", systemImage: "hand.raised.fill") { openURL(AppConfig.privacyURL) }
                    Button("Rate the app", systemImage: "star.fill") { requestReview() }
                    Button("Contact us", systemImage: "envelope.fill") { openURL(contactURL) }
                    LabeledContent {
                        Text("\(AppConfig.version) (\(AppConfig.build))")
                    } label: {
                        Label("Version", systemImage: "info")
                            .labelStyle(SettingsIconLabelStyle())
                    }
                }

                Section {
                    Button("Delete my data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                        .labelStyle(SettingsIconLabelStyle(fill: Theme.danger.opacity(0.14), glyph: Theme.danger))
                        .foregroundStyle(Theme.danger)
                } footer: {
                    Text("Journals, pages and photos are stored only on this phone. Nothing is uploaded.")
                }

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "tray.and.arrow.down") {
                        SampleData.load(in: context, model: model)
                        toast = Toast(symbol: "checkmark.circle.fill", text: "Sample journals added")
                    }
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                        confirmsReset = true
                    }
                    .labelStyle(SettingsIconLabelStyle(fill: Theme.danger.opacity(0.14), glyph: Theme.danger))
                }
                #endif
            }
            .labelStyle(SettingsIconLabelStyle())
            .foregroundStyle(Theme.ink)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .paywallCover($showsPaywall)
            .toast($toast)
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    store.resetMock()
                    model.reset()
                }
            } message: {
                Text("Shows the intro and the survey again and ends the test plan. Your journals stay.")
            }
            .confirmationDialog("Delete all your data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive, action: deleteData)
            } message: {
                Text("Every journal, page, photo and your profile go from this phone. Your plan stays. This cannot be undone.")
            }
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    private func deleteData() {
        JournalStore.deleteAll(in: context)
        PasscodeStore.clear()
        Reminders.cancel()
        model.eraseProfile()
        JournalStore.ensureTutorial(in: context)
        toast = Toast(symbol: "trash", text: "Your data was deleted")
    }
}
