import Foundation

/// Everything the scheduler needs to know about one card.
nonisolated struct ReviewState: Equatable, Sendable {
    var ease: Double
    /// Current gap in days. Fractions are used for same-day relearning.
    var intervalDays: Double
    /// Correct answers in a row.
    var reps: Int
    var lapses: Int
    var due: Date?

    static func new(for algorithm: Algorithm) -> ReviewState {
        ReviewState(ease: SchedulerParams.for(algorithm).startEase, intervalDays: 0, reps: 0, lapses: 0, due: nil)
    }
}
