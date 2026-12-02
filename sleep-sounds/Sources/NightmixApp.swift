import SwiftData
import SwiftUI

@main
struct NightmixApp: App {
    @State private var model: AppModel
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var mixer: Mixer
    private let container: ModelContainer

    init() {
        let container: ModelContainer
        do {
            container = try ModelContainer(for: SavedMix.self, NightSession.self)
        } catch {
            fatalError("The SwiftData store could not be opened: \(error)")
        }
        let model = AppModel()
        self.container = container
        _model = State(initialValue: model)
        // The mixer logs nights straight into the main context, so a timer that ends with the
        // screen off still saves the night.
        _mixer = State(initialValue: Mixer(model: model, context: container.mainContext))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .environment(mixer)
                .task { await store.start(model: model) }
        }
        .modelContainer(container)
    }
}
