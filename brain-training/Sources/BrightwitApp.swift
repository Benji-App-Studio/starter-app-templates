import SwiftData
import SwiftUI

@main
struct BrightwitApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    private let presenter = NotificationPresenter()

    init() {
        presenter.install()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [GameResult.self, TestResult.self, WorkoutDay.self, AchievementUnlock.self])
    }
}
