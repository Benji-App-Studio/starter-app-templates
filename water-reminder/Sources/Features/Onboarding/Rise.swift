import SwiftUI

/// Things come up one after the other, as if the water carried them. They leave at once.
struct Rise: ViewModifier {
    let order: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHere = false

    func body(content: Content) -> some View {
        content
            .opacity(isHere ? 1 : 0)
            .offset(y: isHere || reduceMotion ? 0 : 70)
            .onAppear {
                withAnimation(Motion.arrive.delay(0.12 + Double(order) * 0.06)) { isHere = true }
            }
    }
}

extension View {
    func rise(_ order: Int) -> some View { modifier(Rise(order: order)) }
}
