import SwiftData
import SwiftUI

@main
struct EbblyApp: App {
    @State private var model = AppModel()
    @State private var profile = Profile()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(profile)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [BreathSession.self, BreathTest.self, Reminder.self])
    }
}
