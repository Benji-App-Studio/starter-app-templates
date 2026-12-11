import Foundation

/// One slot of a workout after limitations are applied.
struct Move: Identifiable, Hashable {
    let index: Int
    let original: Exercise
    let exercise: Exercise
    /// Set when `exercise` replaces `original`.
    let swapReason: Limitation?

    var id: Int { index }
}
