import StoreKit
import SwiftData
import SwiftUI

/// Goal and units, reminders, then the rows every template keeps: Theme, Status, Restore, Manage
/// subscription, Terms, Privacy, Rate, Contact, Version; Delete all drinks; and in debug builds
/// Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var editsGoal = false
    @State private var showsManage = false
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var notice: Notice?

    private var goalMl: Int { settings.goalMl(answers: model.answers) }
    private var recommendedMl: Int { GoalMath.recommendedGoalMl(answers: model.answers) }

    var body: some View {
        @Bindable var settings = settings
        @Bindable var model = model
        List {
            Section {
                ScreenTitle(title: "Settings")
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: Theme.Spacing.xs, leading: 0, bottom: 0, trailing: 0))
            }

            Section("Water") {
                SettingsValueRow(
                    title: "Daily goal",
                    systemImage: "target",
                    subtitle: settings.customGoalMl == nil ? "Recommended from your answers" : "Set by you",
                    value: Volume.amount(goalMl, in: settings.unit),
                    action: editGoal
                )
                Picker(selection: $settings.unit) {
                    ForEach(VolumeUnit.allCases) { unit in
                        Text(unit.title).tag(unit)
                    }
                } label: {
                    Label("Units", systemImage: "ruler")
                }
            }

            Section("Reminders") {
                ReminderToggle()
                Picker(selection: $settings.reminderStartHour) {
                    ForEach(ReminderConfig.startHours, id: \.self) { hour in
                        Text(ReminderSchedule.hourText(hour)).tag(hour)
                    }
                } label: {
                    Label("First reminder", systemImage: "sunrise")
                }
                Picker(selection: $settings.reminderEndHour) {
                    ForEach(ReminderConfig.endHours, id: \.self) { hour in
                        Text(ReminderSchedule.hourText(hour)).tag(hour)
                    }
                } label: {
                    Label("Last reminder", systemImage: "moon")
                }
                Picker(selection: $settings.reminderIntervalMinutes) {
                    ForEach(ReminderConfig.intervals) { interval in
                        Text(interval.title).tag(interval.minutes)
                    }
                } label: {
                    Label("How often", systemImage: "timer")
                }
            }

            Section("Appearance") {
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { appearance in
                        Text(appearance.title).tag(appearance)
                    }
                } label: {
                    Label("Theme", systemImage: "circle.lefthalf.filled")
                }
            }

            Section("Subscription") {
                LabeledContent {
                    Text(model.entitled ? "Active" : "Not subscribed")
                        .foregroundStyle(Theme.secondary)
                } label: {
                    Label("Status", systemImage: "checkmark.seal")
                }
                Button(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise", action: restore)
                    .disabled(store.isWorking)
                Button("Manage subscription", systemImage: "creditcard", action: showManage)
            }

            Section("About") {
                Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                Button("Rate the app", systemImage: "star") { requestReview() }
                Button("Contact us", systemImage: "envelope", action: contact)
                LabeledContent {
                    Text("\(AppConfig.version) (\(AppConfig.build))")
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                } label: {
                    Label("Version", systemImage: "info.circle")
                }
            }

            Section("Data") {
                Button("Delete all drinks", systemImage: "trash", role: .destructive, action: askDelete)
                    .foregroundStyle(Theme.destructive)
                    .confirmationDialog("Delete every drink?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete all drinks", role: .destructive, action: deleteAll)
                    } message: {
                        Text("Your history is removed from this phone. Your goal and reminders stay.")
                    }
            }

            #if DEBUG
            Section("Development") {
                Button("Load sample data", systemImage: "square.stack.3d.up", action: loadSamples)
                Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive, action: askReset)
                    .foregroundStyle(Theme.destructive)
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: reset)
                    } message: {
                        Text("Clears onboarding, settings and the mock subscription. Your drinks stay.")
                    }
            }
            #endif
        }
        .listStyle(.insetGrouped)
        .textCase(nil)
        .font(Theme.Typeface.body)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accent)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .pickerStyle(.menu)
        .sheet(isPresented: $editsGoal) {
            AmountSheet(
                title: "Daily goal",
                unit: settings.unit,
                initialMl: goalMl,
                limits: .goal,
                submitTitle: { ml in ml > 0 ? "Set goal to \(Volume.amount(ml, in: settings.unit))" : "Set goal" },
                onSubmit: setGoal,
                secondary: settings.customGoalMl == nil ? nil : AmountSheetAction(
                    title: "Use recommended (\(Volume.amount(recommendedMl, in: settings.unit)))",
                    action: useRecommended
                )
            )
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.termsURL
    }

    private func editGoal() {
        editsGoal = true
    }

    private func setGoal(_ ml: Int) {
        settings.customGoalMl = GoalMath.clamp(ml)
    }

    private func useRecommended() {
        settings.customGoalMl = nil
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func showManage() {
        showsManage = true
    }

    private func contact() {
        openURL(contactURL)
    }

    private func askDelete() {
        confirmsDelete = true
    }

    private func deleteAll() {
        log.deleteAll(context: context)
    }

    #if DEBUG
    private func loadSamples() {
        log.forgetChange()
        SampleData.load(goalMl: goalMl, context: context)
    }

    private func askReset() {
        confirmsReset = true
    }

    private func reset() {
        store.resetMock()
        settings.reset()
        Reminders.cancelAll()
        model.reset()
    }
    #endif
}
