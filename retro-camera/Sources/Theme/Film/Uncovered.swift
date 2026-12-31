import SwiftUI

/// Words that change in place: the old line goes at once, the new one is uncovered from the left.
struct Uncovered: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content.modifier(WordCover(isComing: phase == .willAppear, isGone: phase == .didDisappear))
    }

    /// The new line is uncovered under Reduce Motion too, but as a fade; see `WordCover`.
    static let properties = TransitionProperties(hasMotion: false)
}
