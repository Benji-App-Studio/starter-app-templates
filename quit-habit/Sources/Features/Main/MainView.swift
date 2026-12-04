import SwiftData
import SwiftUI

/// The app after onboarding: four tabs around a centre + button, and the celebration queue.
struct MainView: View {
    @Environment(Celebrations.self) private var celebrations
    @State private var tab: MainTab = .profile
    @State private var showsActions = false
    @State private var celebration: Celebration?

    var body: some View {
        ZStack {
            switch tab {
            case .profile: Text("Profile")
            case .diary: Text("Diary")
            case .circle: Text("Circle")
            case .explore: Text("Explore")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}
