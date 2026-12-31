import SwiftUI

/// A page turn. The page itself stands still: it tells its parts that it is coming or going, and each
/// part marked with `racked(_:)` slides on or off at its own moment.
struct PageTurn: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content.environment(\.pagePhase, phase.value)
    }

    /// False, because the parts fade by themselves under Reduce Motion; `true` lets SwiftUI put a cut in.
    static let properties = TransitionProperties(hasMotion: false)
}

/// A pane that slides out while its neighbour slides in from the other side.
struct PaneTurn: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .modifier(PaneSlide())
            .environment(\.panePhase, phase.value)
    }

    static let properties = TransitionProperties(hasMotion: false)
}

private struct PaneSlide: ViewModifier {
    @Environment(\.panePhase) private var phase
    @Environment(\.paneForward) private var isForward
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let side = isForward ? -phase : phase
        content
            .visualEffect { [reduceMotion, margins = 2 * Theme.Spacing.gutter] effect, proxy in
                effect.offset(x: reduceMotion ? 0 : side * (proxy.size.width + margins))
            }
            .modifier(StillFade(phase: phase))
    }
}

/// The turn under Reduce Motion: the old view fades out, then the new one fades in, so their words never
/// lie over each other. SwiftUI skips the way in of a new view then, so the fade starts by itself.
struct StillFade: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let phase: Double
    @State private var hasAppeared = false

    func body(content: Content) -> some View {
        let isVisible = !reduceMotion || (phase == 0 && hasAppeared)
        content
            .opacity(isVisible ? 1 : 0)
            .animation(reduceMotion ? Motion.stillTurn(isArriving: isVisible) : nil, value: isVisible)
            .onAppear { hasAppeared = true }
    }
}
