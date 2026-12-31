import StoreKit
import SwiftData
import SwiftUI

/// Settings, pushed from Profile: your body numbers, training (units, rest timer, weekly goal),
/// reminders, appearance, then the rows every template keeps: Status, Restore, Manage subscription,
/// Terms, Privacy, Rate, Contact, Version; Delete all data; and in debug builds Load sample data and
/// Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var showsManage = false
    @State private var showsReminders = false
    @State private var notice: Notice?
    @State private var confirmsDeleteAll = false
    @State private var confirmsSample = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                Section {
                    ProfileBasicsPanel()
                        .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Your body")
                }

                Section {
                    VStack(spacing: Theme.Spacing.sm) {
                        TrainingPanel(units: $model.units, restSeconds: $model.restSeconds, weeklyGoal: $model.weeklyGoal)
                        TablePanel {
                            Button { showsReminders = true } label: {
                                SettingsRow(title: "Reminders", symbol: "bell", showsChevron: true) {
                                    Text(model.remindersOn ? "On" : "Off")
                                        .font(Theme.Typeface.label)
                                        .foregroundStyle(model.remindersOn ? Theme.select : Theme.muted)
                                }
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Training")
                }

                Section {
                    TablePanel {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SettingsLabel(title: "Theme", detail: "Dark is the gym-at-night default", symbol: "circle.lefthalf.filled")
                            ChoiceCells(items: Appearance.allCases, selection: $model.appearance) { $0.title }
                        }
                        .padding(Theme.Spacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Appearance")
                }

                Section {
                    TablePanel {
                        SettingsRow(title: "Status", symbol: "checkmark.seal") {
                            Text(model.entitled ? "Pro" : "Free")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(model.entitled ? Theme.gold : Theme.muted)
                        }
                        .accessibilityElement(children: .combine)
                        TableDivider()
                        Button(action: restore) {
                            SettingsRow(title: store.isWorking ? "Restoring…" : "Restore purchases", symbol: "arrow.clockwise", showsChevron: false)
                        }
                        .buttonStyle(PressStyle())
                        .disabled(store.isWorking)
                        TableDivider()
                        Button { showsManage = true } label: {
                            SettingsRow(title: "Manage subscription", symbol: "creditcard")
                        }
                        .buttonStyle(PressStyle())
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Subscription")
                }

                Section {
                    TablePanel {
                        Button { openURL(AppConfig.termsURL) } label: {
                            SettingsRow(title: "Terms of use", symbol: "doc.text")
                        }
                        .buttonStyle(PressStyle())
                        TableDivider()
                        Button { openURL(AppConfig.privacyURL) } label: {
                            SettingsRow(title: "Privacy policy", symbol: "hand.raised")
                        }
                        .buttonStyle(PressStyle())
                        TableDivider()
                        Button { requestReview() } label: {
                            SettingsRow(title: "Rate the app", symbol: "star")
                        }
                        .buttonStyle(PressStyle())
                        TableDivider()
                        Button { openURL(contactURL) } label: {
                            SettingsRow(title: "Contact us", symbol: "envelope")
                        }
                        .buttonStyle(PressStyle())
                        TableDivider()
                        NavigationLink { LicencesView() } label: {
                            SettingsRow(title: "Licences", symbol: "text.page")
                        }
                        .buttonStyle(PressStyle())
                        TableDivider()
                        SettingsRow(title: "Version", symbol: "info.circle") {
                            Text("\(AppConfig.version) (\(AppConfig.build))")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(Theme.muted)
                                .monospacedDigit()
                        }
                        .accessibilityElement(children: .combine)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "About")
                }

                Section {
                    TablePanel {
                        Button(role: .destructive) { confirmsDeleteAll = true } label: {
                            SettingsRow(title: "Delete all data", detail: "Workouts, meals and weigh-ins. Routines stay.",
                                        symbol: "trash", isDestructive: true, showsChevron: false)
                        }
                        .buttonStyle(PressStyle())
                        .confirmationDialog("Delete all data?", isPresented: $confirmsDeleteAll, titleVisibility: .visible) {
                            Button("Delete everything logged", role: .destructive, action: deleteAll)
                        } message: {
                            Text("Every workout, record, meal and weigh-in goes, and reminders stop. Routines stay. This cannot be undone.")
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Data")
                }

                #if DEBUG
                Section {
                    TablePanel {
                        Button { confirmsSample = true } label: {
                            SettingsRow(title: "Load sample data", detail: "Workouts, meals and weigh-ins for screenshots", symbol: "bolt", showsChevron: false)
                        }
                        .buttonStyle(PressStyle())
                        .confirmationDialog("Load sample data?", isPresented: $confirmsSample, titleVisibility: .visible) {
                            Button("Load", action: loadSample)
                        } message: {
                            Text("Adds five weeks of workouts, two weeks of meals and a run of weigh-ins.")
                        }
                        TableDivider()
                        Button(role: .destructive) { confirmsReset = true } label: {
                            SettingsRow(title: "Reset app", symbol: "arrow.counterclockwise", isDestructive: true, showsChevron: false)
                        }
                        .buttonStyle(PressStyle())
                        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                            Button("Reset", role: .destructive, action: resetApp)
                        } message: {
                            Text("Clears onboarding, the mock subscription and everything you logged.")
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Development")
                }
                #endif
            }
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .sheet(isPresented: $showsReminders) { RemindersSheet() }
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: confirmsDeleteAll) { _, new in new }
        .sensoryFeedback(.warning, trigger: confirmsReset) { _, new in new }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    /// Pops any open workout screen first, then deletes.
    private func deleteAll() {
        model.dataGeneration += 1
        model.remindersOn = false
        Reminders.cancelAll()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            DataWipe.deleteLogs(in: context)
        }
    }

    private func loadSample() {
        SampleData.load(model: model, in: context)
        notice = Notice(title: "Sample data loaded", message: "Workouts, meals and weigh-ins are in. Have a look around.")
    }

    /// Back to onboarding first, then the data goes, so no open screen reads a deleted model.
    private func resetApp() {
        model.dataGeneration += 1
        Reminders.cancelAll()
        store.resetMock()
        model.reset()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            DataWipe.deleteEverything(in: context)
        }
    }
}
