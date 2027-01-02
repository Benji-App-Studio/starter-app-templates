import SwiftData
import SwiftUI

@main
struct PetaldayApp: App {
    @State private var model: AppModel
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    private let container: ModelContainer
    private let banner = ReminderBanner()

    init() {
        let model = AppModel()
        do {
            container = try ModelContainer(for: DayLog.self)
        } catch {
            fatalError("The days could not be opened: \(error)")
        }
        DayStamps.moveIfNeeded(in: container.mainContext, model: model)
        _model = State(initialValue: model)
        banner.install()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(container)
    }
}
