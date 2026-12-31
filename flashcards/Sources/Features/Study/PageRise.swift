import SwiftUI

/// The finish and the streak come up from below over the page before them, which drifts up and goes.
/// With Reduce Motion both only fade.
struct PageRise: Transition {
    let isReduced: Bool
    /// The page that comes next covers this one, so it stays visible until then.
    var isCovered = false

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .visualEffect { effect, proxy in
                effect.offset(y: phase == .willAppear && !isReduced ? proxy.size.height + 120 : 0)
            }
            // A plain offset: SwiftUI keeps a page that leaves only while such a value is moving.
            .offset(y: phase == .didDisappear && !isReduced ? -70 : 0)
            .opacity((phase == .didDisappear && !isCovered) || (isReduced && !phase.isIdentity) ? 0 : 1)
    }
}
