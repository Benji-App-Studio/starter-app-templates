import SwiftUI

/// Comes down from above the paper onto its place, like a stamp.
struct Stamped: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .scaleEffect(phase == .willAppear ? 2.4 : 1)
            .offset(y: phase == .willAppear ? -26 : 0)
            .opacity(phase == .willAppear ? 0 : 1)
    }
}
