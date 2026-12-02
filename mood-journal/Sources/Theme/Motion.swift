import SwiftUI

/// Daymood's tempo is soft: colour crossfades of 0.4 to 0.5 s, one easing family (`.smooth`, which
/// never overshoots), and nothing that loops. Motion answers a touch and settles.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.5)
    /// The screen's wash crossfading to a new mood.
    static let wash = Animation.smooth(duration: 0.45)
    /// Content changing in place: the next onboarding prompt, a saved day turning into a page.
    static let step = Animation.smooth(duration: 0.42)
    /// The dial's face settling onto the nearest mood when the finger lifts.
    static let settle = Animation.smooth(duration: 0.32)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.2)
    /// The plant growing into a new stage, and the streak bar filling.
    static let grow = Animation.smooth(duration: growSeconds)
    static let growSeconds = 0.6
    /// A new plant stage starts short at once, then grows.
    static let growStartSeconds = 0.01
    /// The paywall's year filling with colour, once.
    static let fill = Animation.smooth(duration: 1.6)
    /// The pause between plan lines on the last onboarding step (four lines, about 1.5 s).
    static let planLineDelay = Duration.milliseconds(380)
    /// How long Undo stays offered after a day is removed.
    static let undoWindow = Duration.seconds(6)
    /// How long the keyboard takes to rise before the note and Save are scrolled above it.
    static let keyboardRise = Duration.milliseconds(350)
    /// How far new content rises as it fades in. Old content only fades.
    static let rise: CGFloat = 10
    /// The face lifts slightly while held.
    static let lift: CGFloat = 1.06

    /// The next onboarding prompt rises a few points as it fades in. The old one has already faded
    /// out in place before it is removed, so its removal is immediate and nothing slides across.
    static func promptTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: rise)),
                removal: .identity
            )
    }
}
