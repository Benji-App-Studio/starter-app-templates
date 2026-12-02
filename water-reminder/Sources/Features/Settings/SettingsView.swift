import StoreKit
import SwiftData
import SwiftUI

/// Settings in the app's own surfaces, straight on the page: the goal as a raised panel with its
/// glass, then Reminders (with the day's reminder times drawn as a timeline), Display, and the rows
/// every template keeps: Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact,
/// Version; Delete all drinks; and in debug builds Load sample data and Reset app.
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
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                ScreenTitle(title: "Settings", subtitle: "Your goal, reminders and plan")

                GoalPanel(
                    goalMl: goalMl,
                    recommendedMl: recommendedMl,
                    isCustom: settings.customGoalMl != nil,
                    unit: settings.unit,
                    onChange: editGoal,
                    onUseRecommended: useRecommended
                )

                SettingsSection(title: "Reminders") {
                    ReminderTimeline(schedule: settings.schedule, isOn: settings.remindersEnabled)
                        .padding(.vertical, Theme.Spacing.xs)
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: "bell")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .frame(width: Theme.Size.symbolColumn)
                            .accessibilityHidden(true)
                        ReminderToggle()
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                    .frame(minHeight: Theme.Size.row)
                    SettingsRow(title: "First reminder", systemImage: "sunrise", controlSaysTitle: true) {
                        Picker("First reminder", selection: $settings.reminderStartHour) {
                            ForEach(ReminderConfig.startHours, id: \.self) { hour in
                                Text(ReminderSchedule.hourText(hour)).tag(hour)
                            }
                        }
                    }
                    SettingsRow(title: "Last reminder", systemImage: "moon", controlSaysTitle: true) {
                        Picker("Last reminder", selection: $settings.reminderEndHour) {
                            ForEach(ReminderConfig.endHours, id: \.self) { hour in
                                Text(ReminderSchedule.hourText(hour)).tag(hour)
                            }
                        }
                    }
                    SettingsRow(title: "How often", systemImage: "timer", controlSaysTitle: true) {
                        Picker("How often", selection: $settings.reminderIntervalMinutes) {
                            ForEach(ReminderConfig.intervals) { interval in
                                Text(interval.title).tag(interval.minutes)
                            }
                        }
                    }
                }

                SettingsSection(title: "Display") {
                    SettingsRow(title: "Units", systemImage: "ruler", controlSaysTitle: true) {
                        Picker("Units", selection: $settings.unit) {
                            ForEach(VolumeUnit.allCases) { unit in
                                Text(unit.title).tag(unit)
                            }
                        }
                    }
                    SettingsRow(title: "Theme", systemImage: "circle.lefthalf.filled", controlSaysTitle: true) {
                        Picker("Theme", selection: $model.appearance) {
                            ForEach(Appearance.allCases) { appearance in
                                Text(appearance.title).tag(appearance)
                            }
                        }
                    }
                }

                SettingsSection(title: "Subscription") {
                    SettingsRow(title: "Status", systemImage: "checkmark.seal") {
                        Text(model.entitled ? "Active" : "Not subscribed")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    Button(action: restore) {
                        SettingsRow(title: store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(PressStyle())
                    .disabled(store.isWorking)
                    Button(action: showManage) {
                        SettingsRow(title: "Manage subscription", systemImage: "creditcard")
                    }
                    .buttonStyle(PressStyle())
                }

                SettingsSection(title: "About") {
                    Button(action: openTerms) {
                        SettingsRow(title: "Terms of use", systemImage: "doc.text") { OutboundMark() }
                    }
                    .buttonStyle(PressStyle())
                    Button(action: openPrivacy) {
                        SettingsRow(title: "Privacy policy", systemImage: "hand.raised") { OutboundMark() }
                    }
                    .buttonStyle(PressStyle())
                    Button(action: rate) {
                        SettingsRow(title: "Rate the app", systemImage: "star")
                    }
                    .buttonStyle(PressStyle())
                    Button(action: contact) {
                        SettingsRow(title: "Contact us", systemImage: "envelope") { OutboundMark() }
                    }
                    .buttonStyle(PressStyle())
                    SettingsRow(title: "Version", systemImage: "info.circle") {
                        Text("\(AppConfig.version) (\(AppConfig.build))")
                            .font(Theme.Typeface.body)
                            .monospacedDigit()
                            .foregroundStyle(Theme.secondary)
                    }
                    .accessibilityElement(children: .combine)
                }

                SettingsSection(title: "Data") {
                    Button(action: askDelete) {
                        SettingsRow(
                            title: "Delete all drinks",
                            systemImage: "trash",
                            subtitle: "Your goal and reminders stay",
                            isDestructive: true
                        )
                    }
                    .buttonStyle(PressStyle())
                    .confirmationDialog("Delete every drink?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete all drinks", role: .destructive, action: deleteAll)
                    } message: {
                        Text("Your history is removed from this phone. Your goal and reminders stay.")
                    }
                }

                #if DEBUG
                SettingsSection(title: "Development") {
                    Button(action: loadSamples) {
                        SettingsRow(title: "Load sample data", systemImage: "square.stack.3d.up", subtitle: "Three weeks of drinks, ending today")
                    }
                    .buttonStyle(PressStyle())
                    Button(action: askReset) {
                        SettingsRow(title: "Reset app", systemImage: "arrow.counterclockwise", isDestructive: true)
                    }
                    .buttonStyle(PressStyle())
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: reset)
                    } message: {
                        Text("Clears onboarding, settings and the mock subscription. Your drinks stay.")
                    }
                }
                #endif
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .pickerStyle(.menu)
        .tint(Theme.accentInk)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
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

    private func openTerms() {
        openURL(AppConfig.termsURL)
    }

    private func openPrivacy() {
        openURL(AppConfig.privacyURL)
    }

    private func rate() {
        requestReview()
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
