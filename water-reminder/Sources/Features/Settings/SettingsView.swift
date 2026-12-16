import StoreKit
import SwiftData
import SwiftUI

/// Settings, pushed from Home's top-right button: the Pro pass, the reminders and goal cards, drinks, display,
/// and the rows every template keeps: Restore, Manage subscription, Terms, Privacy, Rate, Contact,
/// Version; Delete all data; and in debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(Rewards.self) private var rewards
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var showsPaywall = false
    @State private var showsManage = false
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var notice: Notice?
    @State private var deleted = 0

    private var goalMl: Int { settings.goalMl(answers: model.answers) }

    var body: some View {
        @Bindable var settings = settings
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                SubscriptionCard(isPro: model.entitled) { showsPaywall = true }

                VStack(spacing: Theme.Spacing.sm) {
                    NavigationLink(value: SettingsRoute.reminders) {
                        RemindersCard(isOn: settings.remindersEnabled, window: settings.schedule.windowText,
                                      interval: settings.schedule.intervalText)
                    }
                    NavigationLink(value: SettingsRoute.goal) {
                        GoalCard(amount: Volume.amount(goalMl, in: settings.unit), isCustom: settings.customGoalMl != nil)
                    }
                    SettingsSection {
                        NavigationLink(value: SettingsRoute.beverages) {
                            SettingsRow(title: "Drinks", systemImage: "cup.and.saucer.fill", subtitle: "Choose, order and create drinks",
                                        tint: Theme.mint) { Chevron() }
                        }
                    }
                }
                .buttonStyle(PressStyle())

                SettingsSection {
                    SettingsRow(title: "Units", systemImage: "ruler", tint: Theme.accent, controlSaysTitle: true) {
                        Picker("Units", selection: $settings.unit) {
                            ForEach(VolumeUnit.allCases) { Text($0.symbol).tag($0) }
                        }
                    }
                    SettingsRow(title: "Weight", systemImage: "scalemass", tint: Theme.loaderDeep, controlSaysTitle: true) {
                        Picker("Weight", selection: $settings.weightUnit) {
                            ForEach(WeightUnit.allCases) { Text($0.rawValue).tag($0) }
                        }
                    }
                    SettingsRow(title: "Theme", systemImage: "circle.lefthalf.filled", tint: Theme.ink, controlSaysTitle: true) {
                        Picker("Theme", selection: $model.appearance) {
                            ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                        }
                    }
                    SettingsRow(title: "Animations", systemImage: "sparkles", tint: Theme.gold, controlSaysTitle: true) {
                        Toggle("Animations", isOn: $settings.animations).labelsHidden().tint(Theme.accent)
                    }
                    SettingsRow(title: "Haptics", systemImage: "iphone.radiowaves.left.and.right", tint: Theme.loaderPink, controlSaysTitle: true) {
                        Toggle("Haptics", isOn: $settings.haptics).labelsHidden().tint(Theme.accent)
                    }
                }

                SettingsSection {
                    SettingsRow(title: "Status", systemImage: "checkmark.seal.fill", tint: Theme.mint) {
                        Text(model.entitled ? "Pro" : "Free")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    Button { Task { notice = await store.restore() } } label: {
                        SettingsRow(title: store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise", tint: Theme.accent)
                    }
                    .disabled(store.isWorking)
                    Button { showsManage = true } label: {
                        SettingsRow(title: "Manage subscription", systemImage: "creditcard.fill", tint: Theme.loaderDeep)
                    }
                }
                .buttonStyle(PressStyle())

                SettingsSection {
                    Button { openURL(contactURL) } label: {
                        SettingsRow(title: "Contact us", systemImage: "envelope.fill", tint: Theme.accent) { OutboundMark() }
                    }
                    Button { requestReview() } label: {
                        SettingsRow(title: "Rate the app", systemImage: "star.fill", tint: Theme.gold)
                    }
                    Button { openURL(AppConfig.termsURL) } label: {
                        SettingsRow(title: "Terms of use", systemImage: "doc.text.fill", tint: Theme.secondary) { OutboundMark() }
                    }
                    Button { openURL(AppConfig.privacyURL) } label: {
                        SettingsRow(title: "Privacy policy", systemImage: "hand.raised.fill", tint: Theme.secondary) { OutboundMark() }
                    }
                    SettingsRow(title: "Version", systemImage: "info.circle.fill", tint: Theme.secondary) {
                        Text("\(AppConfig.version) (\(AppConfig.build))")
                            .font(Theme.Typeface.body)
                            .monospacedDigit()
                            .foregroundStyle(Theme.secondary)
                    }
                    .accessibilityElement(children: .combine)
                }
                .buttonStyle(PressStyle())

                SettingsSection {
                    Button { confirmsDelete = true } label: {
                        SettingsRow(title: "Delete all data", systemImage: "trash",
                                    subtitle: "Drinks, characters and challenges", isDestructive: true)
                    }
                    .buttonStyle(PressStyle())
                    .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete all data", role: .destructive, action: deleteAll)
                    } message: {
                        Text("Your drinks, characters, challenges and custom drinks are removed from this phone. Your goal and reminders stay.")
                    }
                }

                #if DEBUG
                SettingsSection(title: "Development") {
                    Button(action: loadSamples) {
                        SettingsRow(title: "Load sample data", systemImage: "square.stack.3d.up", subtitle: "Three weeks of drinks, characters and a challenge")
                    }
                    Button { confirmsReset = true } label: {
                        SettingsRow(title: "Reset app", systemImage: "arrow.counterclockwise", isDestructive: true)
                    }
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: reset)
                    } message: {
                        Text("Clears onboarding, settings, characters and the mock subscription. Your drinks stay.")
                    }
                }
                .buttonStyle(PressStyle())
                #endif
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .pickerStyle(.menu)
        .tint(Theme.accentInk)
        .background(Theme.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationDestination(for: SettingsRoute.self) { route in
            switch route {
            case .reminders: RemindersView()
            case .goal: GoalSettingsView()
            case .beverages: BeveragesView()
            }
        }
        .sheet(isPresented: $showsPaywall) {
            PaywallView { showsPaywall = false }
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .haptic(.warning, trigger: deleted, enabled: settings.haptics)
        .haptic(.selection, trigger: settings.animations, enabled: settings.haptics)
        .haptic(.selection, trigger: settings.haptics, enabled: true) { _, new in new }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.termsURL
    }

    private func deleteAll() {
        deleted += 1
        log.deleteAll(context: context)
        BeverageLibrary.reset(context: context)
        rewards.reset()
    }

    #if DEBUG
    private func loadSamples() {
        SampleData.load(goalMl: goalMl, context: context)
        rewards.loadSample(today: DayKey.key())
    }

    private func reset() {
        store.resetMock()
        settings.reset()
        rewards.reset()
        BeverageLibrary.reset(context: context)
        Reminders.cancelAll()
        model.reset()
    }
    #endif
}
