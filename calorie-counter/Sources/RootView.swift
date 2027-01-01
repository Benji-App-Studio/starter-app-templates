import SwiftUI
import UIKit

/// Shows the first run until it is done, then the app. Screens never open each other; they change
/// `AppModel.funnel`. The plate of the last page lies where the day page has it, so it simply stays.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            if model.funnel == .app {
                MainView().transition(.identity)
            } else {
                KitchenView(today: model.today).transition(.identity)
            }
        }
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model.refreshToday() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            model.refreshToday()
        }
    }
}
