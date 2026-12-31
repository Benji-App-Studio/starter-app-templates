import SwiftUI

/// Slides out of the bottom (or the top) of the screen and back into it, past the safe area. SwiftUI turns it into a
/// fade under Reduce Motion.
struct Drawer: Transition {
    var edge: VerticalEdge = .bottom
    /// How far the safe area and whatever lies below reach beyond the view.
    var beyond: CGFloat = 100

    func body(content: Content, phase: TransitionPhase) -> some View {
        content.visualEffect { [beyond, edge] effect, proxy in
            effect.offset(y: phase.isIdentity ? 0 : (proxy.size.height + beyond) * (edge == .bottom ? 1 : -1))
        }
    }
}
