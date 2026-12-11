import SwiftData
import SwiftUI

@main
struct ThanklyApp: App {
    @State private var model = AppModel()
    @State private var router = Router()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(router)
                .environment(store)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [
            JournalEntry.self, EntryPhoto.self,
            AffirmationFolder.self, FolderAffirmation.self,
            ZenBookmark.self,
            VisionBoard.self, VisionSection.self, VisionPhoto.self,
            ChallengeRun.self,
        ])
    }
}
