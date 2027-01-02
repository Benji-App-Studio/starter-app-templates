import SwiftUI

/// The plans after the first run, then a welcome for somebody who bought.
struct PaywallFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if model.showsProWelcome && model.entitled {
                ProWelcomeView().transition(reduceMotion ? .opacity : .move(edge: .trailing))
            } else {
                PaywallView(reason: .start, isSheet: false) { model.paywallDismissed = true }
                    .transition(reduceMotion ? .opacity : .move(edge: .leading))
            }
        }
        .animation(reduceMotion ? Motion.still : Motion.pull, value: model.entitled)
    }
}
