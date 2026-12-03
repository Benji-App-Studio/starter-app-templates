import SwiftData
import SwiftUI

@main
struct DeepflowApp: App {
    @State private var model: AppModel
    @State private var room: RoomStore
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var timer: FocusTimer
    private let container: ModelContainer

    init() {
        let container: ModelContainer
        do {
            container = try ModelContainer(for: FocusSession.self)
        } catch {
            fatalError("Could not open the session store: \(error)")
        }
        let model = AppModel()
        let room = RoomStore()
        self.container = container
        _model = State(initialValue: model)
        _room = State(initialValue: room)
        // The timer pays out finished sessions itself, also when the app comes back after the end
        // time, so it gets the container's context rather than a view's.
        _timer = State(initialValue: FocusTimer(context: container.mainContext, room: room, model: model))
        AlertPresenter.shared.install()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(room)
                .environment(store)
                .environment(timer)
                .task { await store.start(model: model) }
        }
        .modelContainer(container)
    }
}
