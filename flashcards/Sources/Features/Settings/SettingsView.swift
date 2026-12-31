import StoreKit
import SwiftData
import SwiftUI

/// Premium status, general preferences, then the rows every template keeps: help, privacy, terms,
/// feedback, rate, restore, manage subscription, version and delete data.
struct SettingsView: View {
    @Environment(\.tabBarRoom) private var tabBarRoom
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsReset = false
    @State private var confirmsDelete = false
    @State private var showsGoal = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section {
                    PremiumCard(isActive: model.entitled) { router.askForPro(.overview) }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } header: {
                    Text("Settings")
                        .font(Theme.Typeface.statement)
                        .foregroundStyle(Theme.ink)
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Theme.Spacing.sm, trailing: 0))
                        .accessibilityAddTraits(.isHeader)
                }

                Section("General") {
                    Picker(selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    } label: {
                        Label("Appearance", systemImage: "circle.lefthalf.filled")
                    }
                    Toggle(isOn: $model.hapticsOn) {
                        Label("Haptic feedback", systemImage: "iphone.radiowaves.left.and.right")
                    }
                    Toggle(isOn: $model.remindersOn) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Study reminders")
                                Text("On days with cards, with their number")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                            }
                        } icon: {
                            Image(systemName: "bell")
                        }
                    }
                    if model.remindersOn {
                        DatePicker(selection: $model.reminderTime, displayedComponents: .hourAndMinute) {
                            Label("Reminder time", systemImage: "clock")
                        }
                    }
                    Button { showsGoal = true } label: {
                        LabeledContent {
                            Text("\(model.dailyGoal) cards")
                        } label: {
                            Label("Daily goal", systemImage: "target")
                        }
                    }
                }

                Section("Other") {
                    NavigationLink { HelpCenterView() } label: { Label("Help center", systemImage: "questionmark.circle") }
                    Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                    Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                    Button("Send feedback", systemImage: "envelope") { openURL(contactURL) }
                    Button("Rate us", systemImage: "star") { requestReview() }
                    Button {
                        Task { notice = await store.restore() }
                    } label: {
                        Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }

                Section {
                    Button("Delete all data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                        .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                            Button("Delete everything", role: .destructive) {
                                deleteEverything()
                                notice = Notice(title: "All data deleted", message: "Every deck, folder, card and review is gone.")
                            }
                        } message: {
                            Text("Every deck, folder, card and review on this iPhone will be removed. You cannot get them back.")
                        }
                } footer: {
                    Text("Your decks, cards and progress are stored only on this iPhone. \(AppConfig.name) has no accounts and no servers.")
                }

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "tray.and.arrow.down") {
                        SampleData.load(into: context)
                        notice = Notice(title: "Sample data loaded",
                                        message: "Three decks with three weeks of reviews, so streaks and the calendar fill in.")
                    }
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) { confirmsReset = true }
                        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                            Button("Reset", role: .destructive) {
                                store.resetMock()
                                deleteEverything()
                                router.tab = .home
                                model.reset()
                            }
                        } message: {
                            Text("Clears onboarding, the mock subscription and all data.")
                        }
                }
                #endif
            }
            .foregroundStyle(Theme.ink)
            .contentMargins(.bottom, tabBarRoom, for: .scrollContent)
            .listPage()
            .navigationTitle("Settings")
            .toolbarVisibility(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .sheet(isPresented: $showsGoal) { DailyGoalSheet() }
            .noticeAlert($notice)
            .onChange(of: model.remindersOn) { _, on in
                Task {
                    if on, await !Reminders.requestPermission() {
                        model.remindersOn = false
                        notice = Notice(title: "Notifications are off",
                                        message: "Turn them on for \(AppConfig.name) in the Settings app to get reminders.")
                    }
                    await Reminders.refresh(in: context, model: model)
                }
            }
        }
    }

    /// Every deck, folder, card and answer, and what the app remembers about them.
    private func deleteEverything() {
        router.homePath = []
        router.libraryPath = []
        model.lastCelebration = nil
        context.deleteEverything()
        Task { await Reminders.refresh(in: context, model: model) }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }
}
