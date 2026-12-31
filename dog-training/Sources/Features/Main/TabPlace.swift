import SwiftUI

/// Where a tab's page stands on the strip: in the window, or beside it on the left or the right.
struct TabPlace: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let place: Int
    let isShown: Bool

    func body(content: Content) -> some View {
        content
            .visualEffect { [place, reduceMotion] effect, proxy in
                effect.offset(x: reduceMotion ? 0 : Double(place) * (proxy.size.width + Theme.Spacing.gutter))
            }
            .opacity(reduceMotion && place != 0 ? 0 : 1)
            // There at once when its page comes, gone at once when it has left.
            .transaction { $0.animation = nil } body: { $0.opacity(reduceMotion || isShown ? 1 : 0) }
            .allowsHitTesting(place == 0)
    }
}
