import Foundation

/// The three "what you get" pages near the end of onboarding.
enum FeatureSlide: Hashable {
    /// A live sound tile with a real level slider.
    case sounds
    /// Ready-made mixes fanned out as cards.
    case mixes
    /// The timer that fades out and the night log.
    case timer
}
