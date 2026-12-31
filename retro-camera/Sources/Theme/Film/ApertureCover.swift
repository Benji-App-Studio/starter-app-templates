import SwiftUI

/// What the curtain looks like: the blades, or a dark sheet that fades under Reduce Motion.
struct ApertureCover: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let openness: Double

    var body: some View {
        Group {
            if reduceMotion {
                Theme.Darkroom.background.opacity(1 - openness)
            } else {
                ApertureBlades(openness: openness)
            }
        }
        .ignoresSafeArea()
    }
}
