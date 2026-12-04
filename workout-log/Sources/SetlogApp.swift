import SwiftData
import SwiftUI

@main
struct SetlogApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var navigator = Navigator()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .environment(navigator)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [Routine.self, RoutineEntry.self, Workout.self, WorkoutSet.self, CustomExercise.self,
                         Meal.self, BodyWeightEntry.self])
    }
}
