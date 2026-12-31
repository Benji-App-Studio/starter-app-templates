import SwiftUI

/// Slides out of the bottom of the screen and back into it, past the safe area. SwiftUI turns it into a
/// fade under Reduce Motion.
struct Drawer: Transition {
    /// How far the safe area and whatever lies below reach beyond the view.
    var beyond: CGFloat = 100

    func body(content: Content, phase: TransitionPhase) -> some View {
        content.visualEffect { [beyond] effect, proxy in
            effect.offset(y: phase.isIdentity ? 0 : proxy.size.height + beyond)
        }
    }
}
