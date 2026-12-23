import Foundation
import Observation
import SwiftData

/// One pass through a deck. A missed card goes to the back of the queue until it is answered
/// "Got it". Every answer is scheduled and logged right away, and can be undone.
@Observable
final class StudySession {
    let deck: Deck
    private(set) var queue: [Card]
    private(set) var total: Int
    private(set) var notQuite = 0
    private(set) var gotIt = 0
    private(set) var learned: Set<UUID> = []
    var revealed = false
    private var history: [Step] = []

    private struct Step {
        let card: Card
        let before: ReviewState
        let lastReviewed: Date?
        let lastGrade: Int?
        let grade: Grade
        let log: ReviewLog
        let queue: [Card]
    }

    init(deck: Deck, cards: [Card]) {
        self.deck = deck
        queue = cards
        total = cards.count
    }

    var current: Card? { queue.first }
    var isFinished: Bool { queue.isEmpty }
    var canUndo: Bool { !history.isEmpty }
    var progress: Double { total == 0 ? 1 : Double(learned.count) / Double(total) }

    func preview(_ grade: Grade) -> String {
        guard let card = current else { return "" }
        return Scheduler.shortLabel(Scheduler.preview(card.reviewState, grade: grade, algorithm: deck.algorithm, now: .now))
    }

    func answer(_ grade: Grade, in context: ModelContext, now: Date = .now) {
        guard let card = current else { return }
        let log = ReviewLog(date: now, grade: grade, cardID: card.id, deckID: deck.id)
        history.append(Step(card: card, before: card.reviewState, lastReviewed: card.lastReviewed,
                            lastGrade: card.lastGradeRaw, grade: grade, log: log, queue: queue))
        card.reviewState = Scheduler.review(card.reviewState, grade: grade, algorithm: deck.algorithm, now: now)
        card.lastReviewed = now
        card.lastGradeRaw = grade.rawValue
        context.insert(log)
        queue.removeFirst()
        switch grade {
        case .gotIt:
            gotIt += 1
            learned.insert(card.id)
        case .notQuite:
            notQuite += 1
            queue.append(card)
        }
        revealed = false
    }

    func undo(in context: ModelContext) {
        guard let step = history.popLast() else { return }
        step.card.reviewState = step.before
        step.card.lastReviewed = step.lastReviewed
        step.card.lastGradeRaw = step.lastGrade
        context.delete(step.log)
        queue = step.queue
        switch step.grade {
        case .gotIt:
            gotIt -= 1
            learned.remove(step.card.id)
        case .notQuite:
            notQuite -= 1
        }
        revealed = true
    }

    /// Takes a frozen or moved card out of this session.
    func remove(_ card: Card) {
        guard queue.contains(card) else { return }
        queue.removeAll { $0 == card }
        if !learned.contains(card.id) { total -= 1 }
        revealed = false
    }
}
