import SwiftData
import SwiftUI

@main
struct ClearstreakApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var celebrations = Celebrations()
    private let container: ModelContainer = {
        do {
            return try ModelContainer(for: Schema(AppSchema.models))
        } catch {
            fatalError("Clearstreak could not open its data store: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .environment(celebrations)
                .task { await store.start(model: model) }
        }
        .modelContainer(container)
    }
}
