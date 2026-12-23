import Foundation

/// One feature slide before the questions.
struct OnboardingSlide: Identifiable, Hashable, Sendable {
    enum Art: Hashable, Sendable {
        case tune, tunings, lessons, chords
    }

    let id: Art
    let title: String
    /// The second line, drawn in the accent.
    let highlight: String
    let subtitle: String
}
