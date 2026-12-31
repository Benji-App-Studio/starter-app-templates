import SwiftUI

/// Where a tab's page lies beside the open one: -1 before it, 0 open, 1 after it. A page that is neither
/// coming nor going is out of sight.
struct TabPlace: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let place: Int
    let isShown: Bool

    func body(content: Content) -> some View {
        content
            .visualEffect { [place, reduceMotion] effect, proxy in
                effect.offset(x: reduceMotion ? 0 : Double(place) * proxy.size.width)
            }
            .opacity(reduceMotion && place != 0 ? 0 : 1)
            // There at once when its page comes, gone at once when it has left.
            .transaction { $0.animation = nil } body: { $0.opacity(reduceMotion || isShown ? 1 : 0) }
            .allowsHitTesting(place == 0)
            .accessibilityHidden(place != 0)
    }
}
