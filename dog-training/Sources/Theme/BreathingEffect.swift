import SwiftUI

/// A slow idle breath for Biscuit on the welcome page: the app's only loop. Still under Reduce Motion.
struct BreathingEffect: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.phaseAnimator([false, true]) { view, inhaled in
                view.scaleEffect(inhaled ? Motion.breathScale : 1, anchor: .bottom)
            } animation: { _ in
                Motion.breath
            }
        }
    }
}
