import SwiftData
import SwiftUI

@main
struct LeanHoursApp: App {
    @State private var model: AppModel
    @State private var preferences: FastingPreferences
    @State private var log = FastLog()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    private let container: ModelContainer
    private let reminderAnswer: ReminderAnswer

    init() {
        let model = AppModel()
        let preferences = FastingPreferences(model: model)
        do {
            container = try ModelContainer(for: Fast.self, WeightEntry.self, MealEntry.self, DayLog.self)
        } catch {
            fatalError("The fasts could not be opened: \(error)")
        }
        _model = State(initialValue: model)
        _preferences = State(initialValue: preferences)
        reminderAnswer = ReminderAnswer(container: container, preferences: preferences)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(preferences)
                .environment(log)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(container)
    }
}
