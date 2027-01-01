import SwiftData
import SwiftUI

@main
struct BiteCountApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var notifications = NotificationPresenter()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .task {
                    notifications.install()
                    await store.start(model: model)
                }
        }
        .modelContainer(for: [FoodLog.self, SavedFood.self, WaterLog.self, WeightEntry.self, ActivityLog.self])
    }
}
