import SwiftData
import SwiftUI

@main
struct MarigoldApp: App {
    @State private var model = AppModel()
    @State private var settings = FeedSettings()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var speaker = Speaker()

    init() {
        NavigationTitleStyle.apply()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(settings)
                .environment(store)
                .environment(speaker)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [
            Favorite.self, OwnAffirmation.self, AffirmationCollection.self, CollectionItem.self,
            SeenEntry.self, PracticeDay.self, CustomTheme.self,
        ])
    }
}
