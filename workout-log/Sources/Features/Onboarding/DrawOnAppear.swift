import SwiftUI

/// Draws a chart in once when it appears (`Motion.draw`); under Reduce Motion it is simply there.
struct DrawOnAppear<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = 0.0
    @ViewBuilder let content: (Double) -> Content

    var body: some View {
        content(drawn)
            .onAppear {
                if reduceMotion {
                    drawn = 1
                } else {
                    withAnimation(Motion.draw) { drawn = 1 }
                }
            }
    }
}
