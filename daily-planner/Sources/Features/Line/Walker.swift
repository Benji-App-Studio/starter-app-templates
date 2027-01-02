import SwiftUI

/// Lumi on the rope: the present moment. It balances from foot to foot.
struct Walker: View {
    let facesLeading: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(decorative: "lumi-wake")
            .resizable()
            .scaledToFit()
            .frame(width: Theme.Size.walker, height: Theme.Size.walker)
            .scaleEffect(x: facesLeading ? -1 : 1)
            .phaseAnimator(reduceMotion ? [0.0] : [0.0, 1.0, 0.0, -1.0]) { view, lean in
                view.rotationEffect(.degrees(lean * 5), anchor: .bottom)
                    .offset(y: lean == 0 ? 0 : -1.5)
            } animation: { _ in .easeInOut(duration: 0.55) }
            .accessibilityHidden(true)
    }
}
