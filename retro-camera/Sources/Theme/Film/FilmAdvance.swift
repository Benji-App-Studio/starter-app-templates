import SwiftUI

/// A page turn: the page is one frame on a strip of film. It is wound out as the next one is wound in,
/// with the bar between two frames (when `hasGap`) in the middle.
struct FilmAdvance: Transition {
    var hasGap = true

    func body(content: Content, phase: TransitionPhase) -> some View {
        content.modifier(FilmFrame(phase: phase.value, hasGap: hasGap))
    }

    /// False, because a page fades by itself under Reduce Motion; `true` lets SwiftUI put a cut in.
    static let properties = TransitionProperties(hasMotion: false)
}
