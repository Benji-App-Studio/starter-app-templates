import SwiftUI

/// Two jumps with weight: down first, up long, down short. Dot's answer to a day that is done.
struct Hop: ViewModifier {
    let trigger: Int
    let height: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Pose {
        var rise: CGFloat = 0
        var squash: CGFloat = 1
    }

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: Pose(), trigger: reduceMotion ? 0 : trigger) { view, pose in
            view
                .scaleEffect(x: 2 - pose.squash, y: pose.squash, anchor: .bottom)
                .offset(y: -pose.rise)
        } keyframes: { _ in
            KeyframeTrack(\.squash) {
                CubicKeyframe(0.84, duration: 0.12)
                CubicKeyframe(1.1, duration: 0.14)
                CubicKeyframe(1, duration: 0.2)
                CubicKeyframe(0.88, duration: 0.1)
                CubicKeyframe(1.06, duration: 0.12)
                CubicKeyframe(1, duration: 0.14)
                CubicKeyframe(0.94, duration: 0.08)
                CubicKeyframe(1, duration: 0.14)
            }
            KeyframeTrack(\.rise) {
                CubicKeyframe(0, duration: 0.12)
                CubicKeyframe(height, duration: 0.18)
                CubicKeyframe(0, duration: 0.2)
                CubicKeyframe(0, duration: 0.06)
                CubicKeyframe(height * 0.55, duration: 0.14)
                CubicKeyframe(0, duration: 0.16)
            }
        }
    }
}
