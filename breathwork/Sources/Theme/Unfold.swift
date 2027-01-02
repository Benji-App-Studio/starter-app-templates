import SwiftUI

extension View {
    /// A panel of a page that unfolds downwards when the page comes in, one after the other by `order`.
    func unfolds(_ order: Int) -> some View {
        modifier(Unfold(order: order))
    }
}

private struct Unfold: ViewModifier {
    let order: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var open = false

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(open || reduceMotion ? 0 : -88), axis: (x: 1, y: 0, z: 0), anchor: .top, perspective: 0.5)
            .opacity(open ? 1 : 0)
            .onAppear {
                withAnimation(reduceMotion ? Motion.still : Motion.unfold.delay(Double(order) * Motion.foldStagger)) { open = true }
            }
    }
}

extension AnyTransition {
    /// The old page folds up flat. What comes in unfolds by itself, see `unfolds`.
    static func foldAway(reduceMotion: Bool) -> AnyTransition {
        .asymmetric(insertion: .identity,
                    removal: reduceMotion ? .opacity : .modifier(active: FoldedUp(amount: 1), identity: FoldedUp(amount: 0)))
    }
}

private struct FoldedUp: ViewModifier {
    let amount: Double

    func body(content: Content) -> some View {
        content
            .scaleEffect(x: 1, y: 1 - 0.94 * amount, anchor: .top)
            .opacity(amount > 0.9 ? 0 : 1)
            .brightness(-0.1 * amount)
    }
}
