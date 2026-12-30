import SwiftUI

/// Controls that go under the water when they are not needed and come up out of it when they are.
struct SinkTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        SinkBody(content: content, isUp: phase.isIdentity)
    }
}

private struct SinkBody<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: Content
    let isUp: Bool

    var body: some View {
        content
            .opacity(isUp ? 1 : 0)
            .blur(radius: isUp || reduceMotion ? 0 : Motion.haze)
            .offset(y: isUp || reduceMotion ? 0 : Motion.rise * 2.5)
    }
}
