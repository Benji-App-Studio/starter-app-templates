import StoreKit
import SwiftData
import SwiftUI

/// The app: Home, Library and Settings, with the study screen and the paywall over them when asked for
/// in `Router`.
struct MainView: View {
    @Environment(Router.self) private var router
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        @Bindable var router = router
        TabStrip()
            .fullScreenCover(item: $router.study, onDismiss: askForReview) { StudyView(launch: $0) }
            .proSheet(\.pro, room: Theme.Size.tabBar)
            .onChange(of: scenePhase) { _, phase in
                guard phase == .background else { return }
                Task { await Reminders.refresh(in: context, model: model) }
            }
    }

    private func askForReview() {
        guard model.asksForReview else { return }
        model.asksForReview = false
        Task {
            try? await Task.sleep(for: Motion.beforeReview)
            requestReview()
        }
    }
}
