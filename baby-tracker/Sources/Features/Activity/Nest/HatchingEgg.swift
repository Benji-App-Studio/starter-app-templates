import SwiftUI

/// The egg breaking open, once, as soon as it is shown: it rocks, the upper shell flies off, the chick
/// looks out and the lower shell sinks away.
struct HatchingEgg: View {
    let side: CGFloat
    @State private var hasStarted = false

    private struct Pose {
        var rock = 0.0, lift = 0.0, spin = 0.0, rise = 0.0, sink = 0.0
    }

    var body: some View {
        KeyframeAnimator(initialValue: Pose(), trigger: hasStarted) { pose in
            ZStack {
                Image("art-chick")
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(height: side * NestBowl.chick)
                    .offset(y: side * (0.05 + (1 - pose.rise) * 0.35))
                    .frame(width: side, height: side)
                    // Only what is over the edge of the lower shell can be seen.
                    .mask(alignment: .top) { Rectangle().frame(height: side * (0.6 + pose.sink)) }
                shell("art-shell-bottom")
                    .offset(y: side * (0.17 + pose.sink * 1.0))
                shell("art-shell-top")
                    .rotationEffect(.degrees(pose.spin))
                    .offset(x: side * pose.lift * 0.75, y: side * (-0.13 - pose.lift * 0.95))
            }
            .rotationEffect(.degrees(pose.rock), anchor: .bottom)
        } keyframes: { _ in
            KeyframeTrack(\.rock) {
                CubicKeyframe(-7, duration: 0.14)
                CubicKeyframe(6, duration: 0.18)
                CubicKeyframe(-4, duration: 0.16)
                CubicKeyframe(0, duration: 0.14)
            }
            KeyframeTrack(\.lift) {
                LinearKeyframe(0, duration: 0.62)
                CubicKeyframe(1, duration: 0.7)
            }
            KeyframeTrack(\.spin) {
                LinearKeyframe(0, duration: 0.62)
                CubicKeyframe(110, duration: 0.7)
            }
            KeyframeTrack(\.rise) {
                LinearKeyframe(0, duration: 0.66)
                CubicKeyframe(1, duration: 0.7)
            }
            KeyframeTrack(\.sink) {
                LinearKeyframe(0, duration: 0.95)
                CubicKeyframe(1, duration: 0.75)
            }
        }
        .onAppear { hasStarted = true }
    }

    private func shell(_ name: String) -> some View {
        Image(name)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: side * 0.5)
    }
}
