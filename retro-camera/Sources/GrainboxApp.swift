import SwiftData
import SwiftUI

@main
struct GrainboxApp: App {
    @State private var model = AppModel()
    @State private var studio = StudioModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(studio)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [RollItem.self, Mix.self])
    }
}
