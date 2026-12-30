import SwiftUI

extension View {
    /// A row that comes in with the wind and is taken by it when it is deleted, while the rows under it
    /// close the gap. Change the list inside `withAnimation(Motion.fill)`.
    /// `isBlown` is false for a row that goes for another reason (a filter): that one only fades.
    func blownRow(_ isBlown: Bool = true) -> some View {
        transition(BlownRow(isBlown: isBlown))
    }
}

private struct BlownRow: Transition {
    let isBlown: Bool

    func body(content: Content, phase: TransitionPhase) -> some View {
        content.modifier(BlownRowMovement(phase: phase.value, isBlown: isBlown))
    }

    /// False, because the parts fade by themselves under Reduce Motion; `true` lets SwiftUI put a cut in.
    static let properties = TransitionProperties(hasMotion: false)
}

/// `phase` is -1 before the row is in, 0 in place and 1 when it is gone.
private struct BlownRowMovement: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let phase: Double
    let isBlown: Bool

    func body(content: Content) -> some View {
        let moves = isBlown && !reduceMotion
        content
            .rotationEffect(.degrees(!moves ? 0 : phase * -4), anchor: .bottomLeading)
            .visualEffect { [moves, margins = 2 * Theme.Spacing.gutter] effect, proxy in
                effect.offset(x: !moves ? 0 : phase * (proxy.size.width + margins))
            }
            .opacity(!moves && phase != 0 ? 0 : 1)
    }
}
