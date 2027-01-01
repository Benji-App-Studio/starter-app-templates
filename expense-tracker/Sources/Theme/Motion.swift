import SwiftUI

/// Tallyo moves like paper on a desk: notes slide in and out of envelopes, flaps turn on their crease,
/// pages lie next to each other. Nothing pops and nothing bounces twice. Each movement has a quiet form
/// for Reduce Motion: a short cross-fade, or the end state at once.
enum Motion {
    /// A control answering a finger.
    static let quick = Animation.smooth(duration: 0.2)
    /// Something changing its place or size on a page.
    static let step = Animation.smooth(duration: 0.36)
    /// Notes rising in an envelope or sinking back.
    static let notes = Animation.spring(duration: 0.7, bounce: 0.18)
    /// A flap turning.
    static let flap = Animation.spring(duration: 0.55, bounce: 0.1)
    /// A whole page moving.
    static let page = Animation.smooth(duration: 0.42)
    /// The one fade that Reduce Motion gets.
    static let fade = Animation.easeInOut(duration: 0.2)

    /// How long a note takes to leave its envelope and the screen.
    static let flight: TimeInterval = 1
    /// The editor has to be out of the way before a note may fly.
    static let editorCloses: Duration = .milliseconds(420)
    /// Time between two envelopes of a wave.
    static let wave = 0.055

    static func unlessReduced(_ animation: Animation, _ reduceMotion: Bool) -> Animation {
        reduceMotion ? fade : animation
    }

    /// Pages next to each other: the next one comes from the right, the one before from the left.
    static func strip(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        // The margins of the screen belong to the way, or a strip of the old page stays until the end.
        let margins = Theme.Spacing.gutter * 2
        let next = AnyTransition.move(edge: .trailing).combined(with: .offset(x: margins))
        let before = AnyTransition.move(edge: .leading).combined(with: .offset(x: -margins))
        if reduceMotion { return .opacity }
        return .asymmetric(insertion: forward ? next : before, removal: forward ? before : next)
    }

    /// A row that is laid on a card, or taken away from it.
    static func row(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity))
    }
}
