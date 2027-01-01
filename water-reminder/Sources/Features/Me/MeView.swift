import StoreKit
import SwiftData
import SwiftUI

/// Everything that is set once and then forgotten.
struct MeView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(Rewards.self) private var rewards
    @Environment(PurchaseStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(WaterBody.self) private var water
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var managesPlan = false
    @State private var asksDelete = false
    @State private var asksReset = false
    @State private var notice: Notice?

    private var goalMl: Int { settings.goalMl(answers: model.answers) }

    var body: some View {
        Page(title: "Me") {
            if !model.entitled { proCard }
            group {
                open("drop.fill", "Your glass", "\(Volume.amount(goalMl, in: settings.unit)) a day", .goal)
                RowLine(inset: 40)
                open("bell.fill", "Reminders", reminders, .reminders)
                RowLine(inset: 40)
                open("cup.and.saucer.fill", "My drinks", "Cups, sizes and your own drinks", .myDrinks)
                RowLine(inset: 40)
                open("envelope.fill", "Letters", "Short reads about drinking well", .letters)
            }
            look
            group {
                SettingRow(symbol: "checkmark.seal.fill", title: "Plan") { Text(model.entitled ? "Pro" : "Free") }
                    .accessibilityElement(children: .combine)
                RowLine(inset: 40)
                row("arrow.clockwise", store.isWorking ? "One moment" : "Restore purchases") { Task { notice = await store.restore() } }
                    .disabled(store.isWorking)
                RowLine(inset: 40)
                row("creditcard.fill", "Manage subscription") { managesPlan = true }
            }
            group {
                row("envelope.badge.fill", "Write to us", opens: "arrow.up.right") { openURL(contactURL) }
                RowLine(inset: 40)
                row("star.fill", "Rate the app") { requestReview() }
                RowLine(inset: 40)
                row("doc.text.fill", "Terms of use", opens: "arrow.up.right") { openURL(AppConfig.termsURL) }
                RowLine(inset: 40)
                row("hand.raised.fill", "Privacy policy", opens: "arrow.up.right") { openURL(AppConfig.privacyURL) }
                RowLine(inset: 40)
                SettingRow(symbol: "info.circle.fill", title: "Version") { Text("\(AppConfig.version) (\(AppConfig.build))") }
                    .accessibilityElement(children: .combine)
            }
            group {
                row("trash.fill", "Delete all data", note: "Drinks, friends and challenges", color: Theme.danger) { asksDelete = true }
                    .confirmationDialog("Delete all data?", isPresented: $asksDelete, titleVisibility: .visible) {
                        Button("Delete all data", role: .destructive, action: deleteAll)
                    } message: {
                        Text("Your days, friends, challenges and your own drinks are removed from this phone. Your goal and reminders stay.")
                    }
            }
            #if DEBUG
            group {
                row("square.stack.3d.up.fill", "Load sample data", note: "Three weeks, for pictures of the app") { loadSamples() }
                RowLine(inset: 40)
                row("arrow.counterclockwise", "Reset app", note: "Only in debug builds", color: Theme.danger) { asksReset = true }
                    .confirmationDialog("Reset app?", isPresented: $asksReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: reset)
                    } message: {
                        Text("Clears everything and starts from the first page.")
                    }
            }
            #endif
        }
        .manageSubscriptionsSheet(isPresented: $managesPlan)
        .noticeAlert($notice)
    }

    // MARK: Cards

    private var proCard: some View {
        Card {
            CardTitle("\(AppConfig.name) Pro")
            VStack(alignment: .leading, spacing: 6) {
                ForEach(PaywallConfig.features, id: \.self) { feature in
                    Label { Text(feature) } icon: { Image(systemName: "checkmark").foregroundStyle(Theme.accent) }
                }
            }
            .font(Theme.Typeface.note)
            .foregroundStyle(Theme.secondary)
            MainButton(title: "See the plans", ground: .card) { navigator.askPrice(.general, water: water) }
        }
    }

    private var look: some View {
        @Bindable var settings = settings
        @Bindable var model = model
        return group {
            picker("ruler.fill", "Amounts", $settings.unit, VolumeUnit.allCases) { $0.title }
            RowLine(inset: 40)
            picker("scalemass.fill", "Weight", $settings.weightUnit, WeightUnit.allCases) { $0.title }
            RowLine(inset: 40)
            picker("circle.lefthalf.filled", "Look", $model.appearance, Appearance.allCases) { $0.title }
            RowLine(inset: 40)
            SettingRow(symbol: "water.waves", title: "Moving water") {
                Toggle("Moving water", isOn: $settings.animations).labelsHidden()
            }
            RowLine(inset: 40)
            SettingRow(symbol: "iphone.radiowaves.left.and.right", title: "Taps in the hand") {
                Toggle("Taps in the hand", isOn: $settings.haptics).labelsHidden()
            }
        }
        .tint(Theme.accent)
    }

    private func group(@ViewBuilder _ rows: () -> some View) -> some View {
        Card(padding: Theme.Spacing.md, spacing: 0, content: rows)
    }

    private func open(_ symbol: String, _ title: String, _ note: String, _ sheet: AppSheet) -> some View {
        row(symbol, title, note: note) { navigator.sheet = sheet }
    }

    private func row(_ symbol: String, _ title: String, note: String? = nil, color: Color = Theme.ink, opens: String = "chevron.right",
                     action: @escaping () -> Void) -> some View {
        Button(action: action) { SettingRow(symbol: symbol, title: title, note: note, color: color, opens: opens) }
            .buttonStyle(SinkStyle())
    }

    private func picker<Value: Hashable & Identifiable>(_ symbol: String, _ title: String, _ value: Binding<Value>, _ all: [Value],
                                                        name: @escaping (Value) -> String) -> some View {
        SettingRow(symbol: symbol, title: title) {
            Picker(title, selection: value) {
                ForEach(all) { Text(name($0)).tag($0) }
            }
            .rowMenu()
        }
    }

    private var reminders: String {
        settings.remindersEnabled ? "Every \(settings.schedule.intervalText), \(settings.schedule.windowText)" : "Off"
    }

    // MARK: Actions

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.termsURL
    }

    private func deleteAll() {
        guard log.deleteAll(context: context) else { return }
        BeverageLibrary.reset(context: context)
        rewards.reset()
        water.show(rewards.activeCritter)
    }

    #if DEBUG
    private func loadSamples() {
        SampleData.load(goalMl: goalMl, context: context)
        rewards.loadSample(today: DayKey.key())
        water.show(rewards.activeCritter)
    }

    private func reset() {
        store.resetMock()
        log.deleteAll(context: context)
        settings.reset()
        rewards.reset()
        BeverageLibrary.reset(context: context)
        Reminders.cancelAll()
        UserDefaults.standard.removeObject(forKey: OnboardingStep.key)
        navigator.reset()
        model.reset()
    }
    #endif
}
