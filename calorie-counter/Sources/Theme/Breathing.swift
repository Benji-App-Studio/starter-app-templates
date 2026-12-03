import SwiftUI

/// Berry's idle life: a slow rise and fall from the feet while the screen waits. Still under Reduce Motion.
struct Breathing: ViewModifier {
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

extension View {
    /// Lets a mascot breathe slowly while idle.
    func breathing() -> some View { modifier(Breathing()) }
}
