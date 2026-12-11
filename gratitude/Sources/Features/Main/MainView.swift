import SwiftUI

/// The four tabs of the reference. Profile & Settings, the paywall and a new entry are sheets over them.
struct MainView: View {
    @Environment(Router.self) private var router

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.tab) {
            Tab("Journal", systemImage: "book.closed", value: AppTab.journal) {
                JournalView()
            }
            Tab("Affirmations", systemImage: "heart.text.square", value: AppTab.affirmations) {
                AffirmationsView()
            }
            Tab("Daily Zen", systemImage: "leaf", value: AppTab.zen) {
                ZenView()
            }
            Tab("Vision Board", systemImage: "photo.on.rectangle.angled", value: AppTab.vision) {
                VisionView()
            }
        }
        .sheet(isPresented: $router.showsProfile) {
            ProfileView()
        }
        .sheet(isPresented: $router.showsPaywall) {
            PaywallView(isSheet: true)
        }
        .sheet(item: $router.draft) { draft in
            EntryEditor(draft: draft)
        }
        .sensoryFeedback(.selection, trigger: router.tab)
    }
}
