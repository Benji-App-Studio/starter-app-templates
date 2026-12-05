import SwiftUI

/// The paywall stage after onboarding: the soft paywall, then the Pro welcome after a purchase.
struct PaywallFlow: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            if model.showsProWelcome && model.entitled {
                ProWelcomeView()
                    .transition(.opacity)
            } else {
                PaywallView(isSheet: false) { model.paywallDismissed = true }
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.entitled)
    }
}
