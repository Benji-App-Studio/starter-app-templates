import SwiftUI

/// Comes up from behind the hills to its place in the sky. With Reduce Motion it fades in there.
struct Sunrise: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let isUp: Bool

    func body(content: Content) -> some View {
        content
            .visualEffect { [isUp, reduceMotion, distance = Theme.Size.sunrise] effect, _ in
                effect
                    .rotationEffect(.degrees(isUp || reduceMotion ? 0 : -24))
                    .offset(y: isUp || reduceMotion ? 0 : distance)
            }
            .opacity(isUp || !reduceMotion ? 1 : 0)
    }
}
