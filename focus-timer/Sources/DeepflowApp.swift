import SwiftData
import SwiftUI

@main
struct DeepflowApp: App {
    @State private var model: AppModel
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var preferences: FocusPreferences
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
        let preferences = FocusPreferences(model: model)
        self.container = container
        _model = State(initialValue: model)
        _preferences = State(initialValue: preferences)
        // The timer saves finished sessions itself, also when the app comes back after the end time,
        // so it gets the container's context rather than a view's.
        _timer = State(initialValue: FocusTimer(context: container.mainContext, preferences: preferences))
        AlertPresenter.shared.install()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .environment(preferences)
                .environment(timer)
                .task { await store.start(model: model) }
        }
        .modelContainer(container)
    }
}
