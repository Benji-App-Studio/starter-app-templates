import SwiftUI

/// A page turn. The page itself does not move: it tells its parts that the wind is blowing, and each
/// part marked with `gust(_:)` is carried off or in at its own moment. Parts marked `gustStill()`
/// (header, footer pill) stand still, so they never slide or double.
struct GustTransition: Transition {
    /// True for a whole flow in the cover, false for a page or a step inside one.
    var isFlow = false

    func body(content: Content, phase: TransitionPhase) -> some View {
        content.environment(isFlow ? \.flowPhase : \.stepPhase, phase.value)
    }

    /// False, because the parts fade by themselves under Reduce Motion; `true` lets SwiftUI put a cut in.
    static let properties = TransitionProperties(hasMotion: false)
}
