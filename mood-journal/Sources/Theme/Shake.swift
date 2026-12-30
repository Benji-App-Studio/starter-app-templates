import SwiftUI

extension View {
    /// Moves the view side to side once each time `count` goes up: a wrong passcode. Still under Reduce Motion.
    func shake(_ count: Int, reduceMotion: Bool) -> some View {
        modifier(Shake(count: count, reduceMotion: reduceMotion))
    }
}

private struct Shake: ViewModifier {
    let count: Int
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        let reach: CGFloat = reduceMotion ? 0 : 1
        content.keyframeAnimator(initialValue: CGFloat.zero, trigger: count) { view, x in
            view.offset(x: x * reach)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(-10, duration: 0.07)
                CubicKeyframe(9, duration: 0.09)
                CubicKeyframe(-6, duration: 0.09)
                CubicKeyframe(0, duration: 0.1)
            }
        }
    }
}
