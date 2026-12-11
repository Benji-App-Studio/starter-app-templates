import SwiftUI

/// Applies an animation only while Reduce Motion is off, so fills, scales and slides snap instead.
struct ReducedMotionAnimation<Value: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation
    let value: Value

    func body(content: Content) -> some View {
        content.animation(Motion.animation(animation, reduceMotion: reduceMotion), value: value)
    }
}

extension View {
    /// `animation(_:value:)` that turns off under Reduce Motion.
    func motion<Value: Equatable>(_ animation: Animation, value: Value) -> some View {
        modifier(ReducedMotionAnimation(animation: animation, value: value))
    }
}
