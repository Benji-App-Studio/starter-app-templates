import SwiftUI

/// BiteCount's tempo: quick bites, soft landings. Nothing blows up from a point and nothing only fades:
/// things are bitten, slide over the table, or are put down. Reduce Motion has its own short answer.
enum Motion {
    /// One bite out of the donut.
    static let bite = Animation.easeOut(duration: 0.17)
    /// A food was taken back: the piece grows back.
    static let growBack = Animation.smooth(duration: 0.65)
    /// The donut and the cloth change place between two screens.
    static let table = Animation.smooth(duration: 0.62)
    /// The glass cover comes down.
    static let dome = Animation.smooth(duration: 0.6)
    /// A plate slides in from the next day.
    static let slide = Animation.smooth(duration: 0.45)
    /// Content that moves in place: a row, a tile, a picked answer.
    static let step = Animation.smooth(duration: 0.28)
    /// Press and selection.
    static let quick = Animation.smooth(duration: 0.16)
    /// A number that counts up once.
    static let count = Animation.easeOut(duration: 1.1)

    /// Words that go make room first; the next ones then slide in from the side of the next step.
    static func turn(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        let side: CGFloat = forward ? 1 : -1
        return .asymmetric(
            insertion: .offset(x: 56 * side).combined(with: .opacity).animation(.smooth(duration: 0.36).delay(0.14)),
            removal: .offset(x: -40 * side).combined(with: .opacity).animation(.easeIn(duration: 0.14))
        )
    }

    /// A page that is laid on the table from below.
    static func laid(reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        return .asymmetric(
            insertion: .offset(y: 70).combined(with: .opacity).animation(.smooth(duration: 0.44).delay(0.16)),
            removal: .offset(y: 36).combined(with: .opacity).animation(.easeIn(duration: 0.16))
        )
    }

    /// A whole page or card that goes off to one side while the next one comes in from the other.
    static func pass(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        let side: CGFloat = forward ? 430 : -430
        return .asymmetric(insertion: .offset(x: side), removal: .offset(x: -side))
    }

    /// A logged row comes out from under the row above it.
    static func row(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .offset(y: -18).combined(with: .opacity)
    }
}

extension Motion {
    /// With Reduce Motion things are in their new place at once, with a short fade.
    static func reduced(_ animation: Animation, _ reduceMotion: Bool) -> Animation {
        reduceMotion ? quick : animation
    }
}
