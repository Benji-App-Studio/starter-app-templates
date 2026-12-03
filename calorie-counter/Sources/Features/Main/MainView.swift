import SwiftUI

/// The three tabs: Coach, Journal (first and selected) and Profile.
struct MainView: View {
    @State private var tab = AppTab.journal

    var body: some View {
        TabView(selection: $tab) {
            Tab("Coach", systemImage: "sparkles", value: AppTab.coach) { Text("Coach") }
            Tab("Journal", systemImage: "book.closed", value: AppTab.journal) { Text("Journal") }
            Tab("Profile", systemImage: "person.crop.circle", value: AppTab.profile) { Text("Profile") }
        }
        .tint(Theme.accent)
    }
}
