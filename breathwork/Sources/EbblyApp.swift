import SwiftData
import SwiftUI

@main
struct EbblyApp: App {
    @State private var model: AppModel
    /// iOS gives it the taps on reminders, also the tap that starts the app.
    @State private var taps: ReminderTaps
    @State private var profile = Profile()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var stage = InstrumentStage()

    init() {
        let model = AppModel()
        _model = State(initialValue: model)
        _taps = State(initialValue: ReminderTaps(model: model))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(profile)
                .environment(store)
                .environment(stage)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [BreathSession.self, BreathTest.self, Reminder.self])
    }
}
