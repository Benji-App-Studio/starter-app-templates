import SwiftData
import SwiftUI

@main
struct DailyDotsApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())

    init() {
        NotificationPresenter.shared.install()
    }

    var body: some Scene {
        WindowGroup {
            RootView(stage: model.stage)
                .environment(model)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [Habit.self, Completion.self, MoodEntry.self])
    }
}
