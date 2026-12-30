import SwiftUI

/// A page's old parts on their way out: up, soft and quick, so they never lie under the new ones.
struct LeaveTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        LeaveBody(content: content, phase: phase)
    }
}

private struct LeaveBody<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: Content
    let phase: TransitionPhase

    var body: some View {
        content
            .opacity(phase == .didDisappear ? 0 : 1)
            .blur(radius: phase == .didDisappear && !reduceMotion ? Motion.haze : 0)
            .offset(y: phase == .didDisappear && !reduceMotion ? -Motion.rise : 0)
            .transaction { if phase == .didDisappear { $0.animation = Motion.leave } }
    }
}
