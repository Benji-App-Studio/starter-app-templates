import SwiftUI

/// What follows the quiz: the plans, and after a purchase the "Subscribed" page. Closing either
/// opens the app (the paywall is soft).
struct PaywallFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if model.entitled {
                SubscribedView(onClose: finish)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                PaywallView(onClose: finish)
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.entitled)
        .background(Theme.background.ignoresSafeArea())
    }

    private func finish() {
        model.paywallDismissed = true
    }
}
