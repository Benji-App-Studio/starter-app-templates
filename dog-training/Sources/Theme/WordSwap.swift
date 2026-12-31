import SwiftUI

/// How words and small controls change places: the old one lifts away first, the new one comes up after it.
struct WordSwap: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .offset(y: phase == .willAppear ? 14 : phase == .didDisappear ? -10 : 0)
            .opacity(phase.isIdentity ? 1 : 0)
            .animation(phase == .didDisappear ? Motion.leave : Motion.arrive, value: phase)
    }
}
