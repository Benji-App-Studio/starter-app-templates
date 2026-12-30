import SwiftUI

/// A whole page opening as a circle out of one point (the thing that was tapped, or the streak's
/// flame), and closing back into it.
struct IrisTransition: Transition {
    let origin: UnitPoint

    func body(content: Content, phase: TransitionPhase) -> some View {
        IrisBody(content: content, isOpen: phase.isIdentity, origin: origin)
    }
}

private struct IrisBody<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: Content
    let isOpen: Bool
    let origin: UnitPoint

    var body: some View {
        content
            .mask {
                IrisShape(openness: isOpen || reduceMotion ? 1 : 0, origin: origin)
                    .ignoresSafeArea()
            }
            .opacity(isOpen || !reduceMotion ? 1 : 0)
    }
}
