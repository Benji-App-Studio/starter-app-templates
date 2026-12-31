import SwiftUI

/// Rows that open inside a card: uncovered from the top edge down, and covered again on the way out.
/// SwiftUI turns it into a fade under Reduce Motion.
struct Unfold: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content.mask(alignment: .top) {
            Rectangle().scaleEffect(y: phase.isIdentity ? 1 : 0, anchor: .top)
        }
    }
}
