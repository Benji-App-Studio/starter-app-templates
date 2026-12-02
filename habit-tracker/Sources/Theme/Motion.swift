import SwiftUI

/// Daily Dots moves crisply: one smooth (critically damped) family between 0.20 and 0.28 s, with
/// nothing overshooting. The one exception is the hold fill, which runs linearly because it shows time.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.28)
    /// Content changing in place: the next onboarding question, a key turning done.
    static let step = Animation.smooth(duration: 0.26)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.2)
    /// Ring segments trimming to a new value.
    static let ring = Animation.smooth(duration: 0.28)
    /// Letting go before the hold commits: the ring drains back.
    static let drain = Animation.smooth(duration: 0.24)

    /// How long a hold takes to commit. The ring fills over exactly this time.
    static let holdDuration: Double = 0.6
    static let holdFill = Animation.linear(duration: holdDuration)
    /// How far a finger may drift during a hold before it counts as a scroll instead.
    static let holdSlop: CGFloat = 30
    /// Haptic ticks at these fractions of the hold, rising in strength as the ring closes.
    static let holdTicks: [Double] = [0.35, 0.65, 0.9]

    /// The paywall's month of dots fills once, one dot after another.
    static let dotFillInterval = Duration.milliseconds(28)
    /// The onboarding plan builds one key at a time over about 1.2 s.
    static let planBuildInterval = Duration.milliseconds(300)

    /// How far new content rises as it fades in (the design bar allows at most 12 pt).
    static let rise: CGFloat = 10
    /// A deleted habit's screen pops first; the delete waits this long so nothing reads the gone habit.
    static let popSettle = Duration.milliseconds(450)

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: rise)),
                removal: .opacity
            )
    }
}
