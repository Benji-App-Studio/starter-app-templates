import SwiftData
import SwiftUI

@main
struct TallyoApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())

    var body: some Scene {
        WindowGroup {
            RootView(stage: model.stage)
                .environment(model)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [Entry.self, Category.self, Account.self, EnvelopeMove.self])
    }
}
