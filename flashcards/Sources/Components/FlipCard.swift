import SwiftUI

/// Two faces that turn over in 3D. Under Reduce Motion the faces crossfade instead.
struct FlipCard<Front: View, Back: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let flipped: Bool
    @ViewBuilder var front: Front
    @ViewBuilder var back: Back

    var body: some View {
        ZStack {
            front
                .opacity(flipped ? 0 : 1)
                .rotation3DEffect(.degrees(reduceMotion ? 0 : (flipped ? 180 : 0)), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                .accessibilityHidden(flipped)
            back
                .opacity(flipped ? 1 : 0)
                .rotation3DEffect(.degrees(reduceMotion ? 0 : (flipped ? 0 : -180)), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                .accessibilityHidden(!flipped)
        }
        .animation(reduceMotion ? Motion.step : Motion.flip, value: flipped)
        .accessibilityElement(children: .contain)
    }
}
