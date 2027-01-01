import SwiftData
import SwiftUI

@main
struct SipwellApp: App {
    @State private var model: AppModel
    @State private var settings: HydrationSettings
    @State private var log = DrinkLog()
    @State private var rewards = Rewards()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    private let container: ModelContainer
    private let reminderAnswer: ReminderAnswer

    init() {
        let model = AppModel()
        let settings = HydrationSettings()
        do {
            container = try ModelContainer(for: Drink.self, DayGoal.self, Beverage.self)
        } catch {
            fatalError("The drinks could not be opened: \(error)")
        }
        _model = State(initialValue: model)
        _settings = State(initialValue: settings)
        reminderAnswer = ReminderAnswer(container: container, model: model, settings: settings)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(settings)
                .environment(log)
                .environment(rewards)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(container)
    }
}
