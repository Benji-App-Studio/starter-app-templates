import SwiftUI

/// Slides out of its own edge of the screen, past the safe area. SwiftUI turns it into a fade
/// under Reduce Motion.
struct Drawer: Transition {
    nonisolated enum Edge { case top, bottom }

    let edge: Edge
    /// How far the safe area and the padding reach beyond the view.
    var beyond: CGFloat = 100

    func body(content: Content, phase: TransitionPhase) -> some View {
        content.visualEffect { [edge, beyond] effect, proxy in
            let distance = proxy.size.height + beyond
            return effect.offset(y: phase.isIdentity ? 0 : (edge == .top ? -distance : distance))
        }
    }
}
