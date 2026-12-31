import SwiftUI

/// Noa's mat glides in over the floor from the right, and the one before it glides out to the left.
struct GlideTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        let place = phase.value
        content.visualEffect { view, proxy in
            view.offset(x: -place * proxy.size.width * 1.2)
        }
    }
}
