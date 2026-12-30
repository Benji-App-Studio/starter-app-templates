import SwiftUI

/// A part of a page that arrives in its turn: it rises out of a haze after the parts before it.
/// It plays once, when the part first appears.
struct RevealModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let order: Int
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .blur(radius: shown || reduceMotion ? 0 : Motion.haze)
            .scaleEffect(shown || reduceMotion ? 1 : 0.96, anchor: .top)
            .offset(y: shown || reduceMotion ? 0 : Motion.rise)
            .onAppear {
                guard !shown else { return }
                withAnimation(Motion.respecting(reduceMotion, .smooth(duration: 0.62))
                    .delay(Motion.lead + Double(order) * Motion.stagger)) { shown = true }
            }
    }
}

extension View {
    /// Arrives after `order` other parts of its page.
    func reveal(_ order: Int = 0) -> some View { modifier(RevealModifier(order: order)) }
}
