import SwiftUI

/// What follows onboarding: "your plan is ready", the invite code, the plans, and on close the
/// wheel and the one-time offer. Closing the offer opens the app (the paywall is soft).
struct PaywallFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: PaywallStep = .planReady

    var body: some View {
        ZStack {
            switch step {
            case .planReady:
                PlanReadyView { go(.invite) }
            case .invite:
                InviteCodeView(onAccepted: { go(.youreIn) }, onSkip: { go(.plans) })
            case .youreIn:
                YoureInView { go(.plans) }
            case .plans:
                PlansView(onClose: { go(.wheel) })
            case .wheel:
                OfferWheelView { go(.offer) }
            case .offer:
                OfferView(onClose: finish)
            }
        }
        .id(step)
        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        .animation(Motion.screen, value: step)
        .background(Theme.background.ignoresSafeArea())
        .statusBarScrim()
    }

    private func go(_ next: PaywallStep) {
        step = next
    }

    private func finish() {
        model.paywallDismissed = true
    }
}
