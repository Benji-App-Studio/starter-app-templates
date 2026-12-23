import Foundation
import SwiftData

@Model
final class Card {
    var id: UUID
    var front: String
    var back: String
    var createdAt: Date
    var isFrozen: Bool
    var ease: Double
    var intervalDays: Double
    var reps: Int
    var lapses: Int
    var due: Date?
    var lastReviewed: Date?
    var lastGradeRaw: Int?
    var deck: Deck?

    init(front: String, back: String, algorithm: Algorithm = .general, createdAt: Date = .now) {
        id = UUID()
        self.front = front
        self.back = back
        self.createdAt = createdAt
        isFrozen = false
        let state = ReviewState.new(for: algorithm)
        ease = state.ease
        intervalDays = 0
        reps = 0
        lapses = 0
    }

    var reviewState: ReviewState {
        get { ReviewState(ease: ease, intervalDays: intervalDays, reps: reps, lapses: lapses, due: due) }
        set {
            ease = newValue.ease
            intervalDays = newValue.intervalDays
            reps = newValue.reps
            lapses = newValue.lapses
            due = newValue.due
        }
    }

    /// New cards are always due; reviewed cards when their date has come.
    func isDue(before date: Date) -> Bool {
        guard let due else { return true }
        return due < date
    }

    func status(for algorithm: Algorithm) -> LearningStatus {
        guard lastReviewed != nil else { return .notStudied }
        if algorithm == .fast {
            return lastGradeRaw == Grade.gotIt.rawValue ? .mastered : .learning
        }
        return intervalDays >= Scheduler.masteredDays ? .mastered : .learning
    }

    func resetProgress(algorithm: Algorithm) {
        reviewState = .new(for: algorithm)
        lastReviewed = nil
        lastGradeRaw = nil
    }
}
