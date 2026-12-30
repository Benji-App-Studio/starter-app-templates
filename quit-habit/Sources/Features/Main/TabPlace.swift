import SwiftUI

/// Where a tab stands beside the open one. Tabs slide past each other; one that is neither arriving nor
/// leaving waits out of sight.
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
            // There at once when its slide begins, gone at once when it is over.
            .transaction { $0.animation = nil } body: { $0.opacity(reduceMotion || isShown ? 1 : 0) }
            .allowsHitTesting(place == 0)
            .accessibilityHidden(place != 0)
    }
}
