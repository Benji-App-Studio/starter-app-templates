import Foundation
import Observation
import SwiftData

/// One pass through a set of cards from one deck or from many. Each card follows the algorithm of its
/// own deck. A missed card goes to the back of the queue until it is answered "Got it". Every answer is
/// scheduled and logged right away, and can be undone.
@Observable
final class StudySession {
    private(set) var queue: [Card]
    private(set) var total: Int
    /// Counts answers and undos. The study table keys its top card by this, because a missed card can
    /// follow itself.
    private(set) var turn = 0
    /// Answers given, undone ones not counted.
    private(set) var answered = 0
    private(set) var learned: Set<UUID> = []
    /// Cards that needed more than one try, in the order they were first missed.
    private(set) var missed: [Card] = []
    var revealed = false

    private var history: [Step] = []

    private struct Step {
        let card: Card
        let before: ReviewState
        let lastReviewed: Date?
        let lastGrade: Int?
        let grade: Grade
        let log: ReviewLog
        let isFirstMiss: Bool
    }

    init(cards: [Card]) {
        queue = cards
        total = cards.count
    }

    var current: Card? { queue.first }
    var isFinished: Bool { queue.isEmpty }
    var lastGrade: Grade? { history.last?.grade }

    /// Every card answered in this session.
    var seen: [Card] {
        var known: Set<UUID> = []
        return history.map(\.card).filter { known.insert($0.id).inserted }
    }

    /// Cards answered "Got it" without a miss before it.
    var rightFirstTime: Int { learned.subtracting(missed.map(\.id)).count }

    func preview(_ grade: Grade) -> String {
        guard let card = current else { return "" }
        return Scheduler.shortLabel(Scheduler.preview(card.reviewState, grade: grade, algorithm: card.algorithm, now: .now))
    }

    func answer(_ grade: Grade, in context: ModelContext, now: Date = .now) {
        guard let card = current, let deck = card.deck else { return }
        let log = ReviewLog(date: now, grade: grade, cardID: card.id, deckID: deck.id)
        let isFirstMiss = grade == .notQuite && !missed.contains(card)
        history.append(Step(card: card, before: card.reviewState, lastReviewed: card.lastReviewed,
                            lastGrade: card.lastGradeRaw, grade: grade, log: log, isFirstMiss: isFirstMiss))
        card.reviewState = Scheduler.review(card.reviewState, grade: grade, algorithm: deck.algorithm, now: now)
        card.lastReviewed = now
        card.lastGradeRaw = grade.rawValue
        context.insert(log)
        queue.removeFirst()
        switch grade {
        case .gotIt:
            learned.insert(card.id)
        case .notQuite:
            if isFirstMiss { missed.append(card) }
            queue.append(card)
        }
        revealed = false
        answered += 1
        turn += 1
    }

    /// Puts the last answered card back on top, with the progress it had before.
    func undo(in context: ModelContext) {
        guard let step = history.popLast() else { return }
        step.card.reviewState = step.before
        step.card.lastReviewed = step.lastReviewed
        step.card.lastGradeRaw = step.lastGrade
        context.delete(step.log)
        switch step.grade {
        case .gotIt:
            learned.remove(step.card.id)
        case .notQuite:
            if step.isFirstMiss { missed.removeAll { $0 == step.card } }
            queue.removeAll { $0 == step.card }
        }
        queue.insert(step.card, at: 0)
        revealed = true
        answered -= 1
        turn += 1
    }

    /// Takes a frozen, moved or deleted card out of this session. Its answers can no longer be undone.
    func remove(_ card: Card) {
        guard queue.contains(card) else { return }
        let wasOnTop = current == card
        queue.removeAll { $0 == card }
        history.removeAll { $0.card == card }
        missed.removeAll { $0 == card }
        total -= 1
        if wasOnTop {
            revealed = false
            turn += 1
        }
    }
}
