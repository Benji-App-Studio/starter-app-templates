import SwiftUI

/// Words that make room for the next ones: the old ones leave fast and to the side, then the new ones
/// bring themselves in with `comesIn`.
struct StepSwap: Transition {
    let forward: Bool

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .offset(x: phase == .didDisappear ? (forward ? -36 : 36) : 0)
            .opacity(phase == .didDisappear ? 0 : 1)
            .animation(Motion.leave, value: phase)
    }
}
