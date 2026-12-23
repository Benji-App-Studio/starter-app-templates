import SwiftData
import SwiftUI

@main
struct StridelyApp: App {
    @State private var model = AppModel()
    @State private var profile = Profile()
    @State private var sync = ActivitySync()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(profile)
                .environment(sync)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [DayActivity.self, WorkoutRecord.self, WeightEntry.self, ChallengeRun.self])
    }
}
