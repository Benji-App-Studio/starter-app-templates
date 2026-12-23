import SwiftData
import SwiftUI

@main
struct GoodpupApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var sounds = SoundPlayer()
    @State private var walker = WalkTracker()
    @State private var notifications = NotificationPresenter()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .environment(sounds)
                .environment(walker)
                .task {
                    notifications.install()
                    await store.start(model: model)
                }
        }
        .modelContainer(for: [
            LessonRecord.self, MasteredCommand.self, TrainingSession.self, ChecklistTick.self,
            Walk.self, CareEvent.self, HealthCheck.self, Moment.self,
        ])
    }
}
