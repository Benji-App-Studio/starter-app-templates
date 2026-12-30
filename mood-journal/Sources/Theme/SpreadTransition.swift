import SwiftUI

/// A colour spreading over the last one from `origin`, with a soft edge. The old colour stays under
/// it until it is covered.
struct SpreadTransition: Transition {
    let origin: UnitPoint

    func body(content: Content, phase: TransitionPhase) -> some View {
        SpreadBody(content: content, phase: phase, origin: origin)
    }
}

private struct SpreadBody<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: Content
    let phase: TransitionPhase
    let origin: UnitPoint

    var body: some View {
        let waits = phase == .willAppear
        content
            .mask {
                IrisShape(openness: waits && !reduceMotion ? 0 : 1, origin: origin)
                    .fill(.black)
                    .blur(radius: waits && !reduceMotion ? Motion.haze * 2 : 0)
            }
            // Not quite 1 at the end, so that the old colour has something to animate and stays.
            .opacity(waits && reduceMotion ? 0 : phase == .didDisappear ? 0.99 : 1)
    }
}
