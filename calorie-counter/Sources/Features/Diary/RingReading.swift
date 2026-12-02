import Foundation

/// What VoiceOver reads for a set of rings.
enum RingReading {
    /// A real day: what is left (or over) against the target, for calories and each macro.
    case progress
    /// A preview (welcome, paywall): the target itself, not food eaten.
    case target
}
