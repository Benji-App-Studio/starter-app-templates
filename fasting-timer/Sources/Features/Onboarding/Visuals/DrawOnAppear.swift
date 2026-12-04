import SwiftUI

/// Animates a 0→1 value once when the view appears; with Reduce Motion it starts at 1.
struct DrawOnAppear<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var amount: Double = 0
    var animation: Animation = .smooth(duration: 0.9)
    @ViewBuilder let content: (Double) -> Content

    var body: some View {
        content(amount)
            .onAppear {
                if reduceMotion {
                    amount = 1
                } else {
                    withAnimation(animation.delay(0.15)) { amount = 1 }
                }
            }
    }
}
