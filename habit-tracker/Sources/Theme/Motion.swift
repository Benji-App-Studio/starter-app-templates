import SwiftUI

/// Daily Dots moves like a print shop: things roll, sheets slide over sheets, and words come on with
/// the edge of a roller. Nothing pops and nothing bounces twice. Each movement has a quiet form for
/// Reduce Motion: a short cross-fade, or the end state at once.
enum Motion {
    /// A control answering a finger.
    static let quick = Animation.smooth(duration: 0.2)
    /// Something changing its place or size on a page.
    static let step = Animation.smooth(duration: 0.38)
    /// A sheet of paper sliding in or out.
    static let sheet = Animation.spring(duration: 0.55, bounce: 0.12)
    /// Words coming on behind the roller's edge.
    static let words = Animation.easeOut(duration: 0.5)
    /// Dot rolling along the tab bar.
    static let roll = Animation.spring(duration: 0.45, bounce: 0.18)
    /// The one fade that Reduce Motion gets.
    static let fade = Animation.easeInOut(duration: 0.2)

    /// How long Dot takes to roll over a sheet.
    static let pass: TimeInterval = 0.85
    /// How long ink takes to lift off again.
    static let lift: TimeInterval = 0.4

    static func unlessReduced(_ animation: Animation, _ reduceMotion: Bool) -> Animation {
        reduceMotion ? fade : animation
    }

    /// New words come on from the left behind a soft edge; the old ones go the same way first.
    static func words(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .asymmetric(
            insertion: .modifier(active: InkEdge(shown: 0), identity: InkEdge(shown: 1)).animation(words.delay(0.16)),
            removal: .modifier(active: InkEdge(shown: 0, leaving: true), identity: InkEdge(shown: 1, leaving: true)).animation(.easeIn(duration: 0.18))
        )
    }

    /// Pages of paper next to each other: the next one comes from the right, the one before from the left.
    static func strip(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        // The margins of the screen belong to the way, or a strip of the old page stays until the end.
        let margins = Theme.Spacing.gutter * 2
        let next = AnyTransition.move(edge: .trailing).combined(with: .offset(x: margins))
        let before = AnyTransition.move(edge: .leading).combined(with: .offset(x: -margins))
        if reduceMotion { return .opacity }
        return .asymmetric(insertion: forward ? next : before, removal: forward ? before : next)
    }
}
