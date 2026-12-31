import SwiftUI

extension View {
    /// Rises into place when its page opens, one after the other in the order given. `wait` holds them all back
    /// until something above them has made room.
    func comesIn(_ order: Int, wait: Double = 0) -> some View { modifier(ComesIn(order: order, wait: wait)) }
}

private struct ComesIn: ViewModifier {
    let order: Int
    let wait: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isIn = false

    func body(content: Content) -> some View {
        content
            .offset(y: isIn || reduceMotion ? 0 : 26)
            .opacity(isIn ? 1 : 0)
            .onAppear {
                withAnimation(reduceMotion ? Motion.reduced(Motion.arrive, reduceMotion: true) : Motion.arrive.delay(wait + Double(order) * 0.07)) { isIn = true }
            }
    }
}
