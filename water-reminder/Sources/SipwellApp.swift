import SwiftData
import SwiftUI

@main
struct SipwellApp: App {
    @State private var model = AppModel()
    @State private var settings = HydrationSettings()
    @State private var log = DrinkLog()
    @State private var rewards = Rewards()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())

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
        .modelContainer(for: [Drink.self, DayGoal.self, Beverage.self])
    }
}
