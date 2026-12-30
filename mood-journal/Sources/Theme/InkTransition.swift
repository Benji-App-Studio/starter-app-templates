import SwiftUI

/// Words that change: the old line leaves at once and quickly, the new one writes itself in.
/// Give the text an `id` that changes with its words.
struct InkTransition: Transition {
    var characters = 20

    func body(content: Content, phase: TransitionPhase) -> some View {
        InkTransitionBody(content: content, phase: phase, characters: characters)
    }

    static var properties: TransitionProperties { TransitionProperties(hasMotion: true) }
}

private struct InkTransitionBody<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: Content
    let phase: TransitionPhase
    let characters: Int

    var body: some View {
        if reduceMotion {
            content.opacity(phase.isIdentity ? 1 : 0)
        } else {
            content
                .transaction { transaction in
                    guard !transaction.disablesAnimations else { return }
                    transaction.animation = phase == .didDisappear
                        ? .easeIn(duration: 0.18)
                        : .linear(duration: Motion.ink(characters)).delay(Motion.lead)
                } body: { view in
                    view
                        .textRenderer(InkRenderer(progress: phase == .willAppear ? 0 : 1))
                        .opacity(phase == .didDisappear ? 0 : 1)
                        .blur(radius: phase == .didDisappear ? Motion.haze / 2 : 0)
                }
        }
    }
}
