import SwiftData
import SwiftUI

@main
struct RecalloApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var router = Router()
    @State private var speaker = Speaker()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .environment(router)
                .environment(speaker)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [Deck.self, Folder.self, Card.self, ReviewLog.self])
    }
}
