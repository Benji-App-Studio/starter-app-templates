import SwiftData
import SwiftUI

@main
struct LeanHoursApp: App {
    @State private var model: AppModel
    @State private var preferences: FastingPreferences
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var notifications = NotificationPresenter()

    init() {
        let model = AppModel()
        _model = State(initialValue: model)
        _preferences = State(initialValue: FastingPreferences(model: model))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(preferences)
                .environment(store)
                .task {
                    notifications.install()
                    await store.start(model: model)
                }
        }
        .modelContainer(for: [Fast.self, WeightEntry.self, MealEntry.self, DayLog.self])
    }
}
