import SwiftUI

/// The three tabs: Coach, Journal (where the app opens) and Profile.
struct MainView: View {
    @State private var tab = AppTab.journal

    var body: some View {
        TabView(selection: $tab) {
            Tab("Coach", systemImage: "house", value: AppTab.coach) { CoachView() }
            Tab("Journal", systemImage: "list.clipboard", value: AppTab.journal) { JournalView() }
            Tab("Profile", systemImage: "person", value: AppTab.profile) { ProfileView() }
        }
        .tint(Theme.ink)
        .sensoryFeedback(.selection, trigger: tab)
    }
}
