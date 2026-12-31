import Foundation

/// Today's study across decks: every review that has come due, then new cards up to the daily goal.
struct TodayPlan {
    let reviews: [Card]
    let new: [Card]
    /// Different cards already answered today.
    let studied: Int
    let goal: Int

    init(decks: [Deck], studied: Int, goal: Int, now: Date = .now) {
        let waiting = Self.waiting(in: decks, now: now)
        reviews = waiting.reviews
        new = Array(waiting.new.prefix(max(0, goal - studied - waiting.reviews.count)))
        self.studied = studied
        self.goal = goal
    }

    var cards: [Card] { reviews + new }

    /// Reviews first, the oldest at the front, then new cards taken from each deck in turn.
    static func cards(from decks: [Deck], newLimit: Int, now: Date = .now) -> [Card] {
        let waiting = waiting(in: decks, now: now)
        return waiting.reviews + waiting.new.prefix(newLimit)
    }

    private static func waiting(in decks: [Deck], now: Date) -> (reviews: [Card], new: [Card]) {
        let perDeck = decks.map { $0.cardsForToday(now: now) }
        let reviews = perDeck.flatMap { $0.filter { $0.due != nil } }.sorted { ($0.due ?? now) < ($1.due ?? now) }
        let new = perDeck.map { $0.filter { $0.due == nil } }
        let longest = new.map(\.count).max() ?? 0
        let inTurn = (0..<longest).flatMap { row in new.compactMap { row < $0.count ? $0[row] : nil } }
        return (reviews, inTurn)
    }
}
