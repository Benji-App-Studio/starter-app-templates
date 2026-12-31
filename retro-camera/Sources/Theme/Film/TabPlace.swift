import SwiftUI

/// Where a tab's page lies on the strip beside the open one: -1 before it, 0 open, 1 after it. The bar
/// between two frames is drawn at both edges. A page that is neither coming nor going is out of sight.
struct TabPlace: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let place: Int
    let isShown: Bool

    func body(content: Content) -> some View {
        let gap = Motion.frameGap
        content
            .overlay {
                if !reduceMotion {
                    HStack(spacing: 0) {
                        FilmGap().frame(width: gap)
                        Spacer(minLength: 0)
                        FilmGap().frame(width: gap)
                    }
                    .padding(.horizontal, -gap)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                }
            }
            .visualEffect { [place, reduceMotion] effect, proxy in
                effect.offset(x: reduceMotion ? 0 : Double(place) * (proxy.size.width + gap))
            }
            .opacity(reduceMotion && place != 0 ? 0 : 1)
            // There at once when its page comes, gone at once when it has left.
            .transaction { $0.animation = nil } body: { $0.opacity(reduceMotion || isShown ? 1 : 0) }
            .allowsHitTesting(place == 0)
            .accessibilityHidden(place != 0)
    }
}
