import SwiftData
import SwiftUI

@main
struct HushdayApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var notifications = NotificationPresenter()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .task {
                    notifications.install { [model] id in
                        guard model.stage == .app else { return }
                        model.startLog(LogRequest(attackID: id, showSummary: true))
                    }
                    await store.start(model: model)
                }
        }
        .modelContainer(for: [Attack.self, DiaryItem.self])
    }
}
