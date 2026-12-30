import SwiftUI

/// One picture melting into the next: the old one softens and grows away while the new one comes
/// into focus from behind it.
struct MeltTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        MeltBody(content: content, phase: phase)
    }
}

private struct MeltBody<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: Content
    let phase: TransitionPhase

    var body: some View {
        content
            .blur(radius: phase.isIdentity || reduceMotion ? 0 : Motion.haze * 1.4)
            .scaleEffect(reduceMotion || phase.isIdentity ? 1 : phase == .willAppear ? 0.8 : 1.16)
            .opacity(phase.isIdentity ? 1 : 0)
    }
}
