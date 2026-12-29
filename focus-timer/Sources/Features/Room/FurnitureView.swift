import SwiftUI

/// One piece of furniture. A tap makes it lean and settle, from its feet or from its nail.
struct FurnitureView: View {
    let item: DecorItem
    let width: CGFloat
    let onTap: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var taps = 0

    var body: some View {
        let anchor: UnitPoint = item.slot.hangs ? .top : .bottom
        return Image(decorative: item.art)
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .keyframeAnimator(initialValue: 0.0, trigger: taps) { content, angle in
                content.rotationEffect(.degrees(angle), anchor: anchor)
            } keyframes: { _ in
                CubicKeyframe(reduceMotion ? 0 : Motion.lean, duration: 0.14)
                CubicKeyframe(reduceMotion ? 0 : -Motion.lean * 0.6, duration: 0.18)
                CubicKeyframe(reduceMotion ? 0 : Motion.lean * 0.25, duration: 0.18)
                CubicKeyframe(0, duration: 0.2)
            }
            .onTapGesture {
                taps += 1
                onTap()
            }
    }
}
