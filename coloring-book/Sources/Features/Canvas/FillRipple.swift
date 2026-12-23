import SwiftUI

/// A ring that opens and fades where a fill landed. The one moving thing on the canvas.
struct FillRipple: View {
    let color: Color
    /// Changes with every fill.
    let trigger: Int

    var body: some View {
        Circle()
            .strokeBorder(color, lineWidth: 3)
            .frame(width: 72, height: 72)
            .keyframeAnimator(initialValue: Frame(), trigger: trigger) { content, frame in
                content
                    .scaleEffect(frame.scale)
                    .opacity(frame.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.scale) {
                    CubicKeyframe(0.2, duration: 0.01)
                    CubicKeyframe(1, duration: Motion.rippleSeconds)
                }
                KeyframeTrack(\.opacity) {
                    CubicKeyframe(0.9, duration: 0.01)
                    CubicKeyframe(0, duration: Motion.rippleSeconds)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private struct Frame {
        var scale: CGFloat = 0.2
        var opacity: Double = 0
    }
}
