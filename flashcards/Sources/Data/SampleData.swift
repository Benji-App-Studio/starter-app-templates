import Foundation
import SwiftData

/// Development data: three starter decks with backdated reviews so stats, streaks and the
/// calendar have something to show.
enum SampleData {
    static func load(into context: ModelContext, now: Date = .now) {
        let calendar = Calendar.current
        let ids = ["spanish", "capitals", "body"]
        let folder = Folder(name: "Travel", emoji: "✈️", sortIndex: context.nextFolderIndex())
        context.insert(folder)
        for (offset, id) in ids.enumerated() {
            guard let starter = StarterDecks.deck(id: id) else { continue }
            let deck = starter.install(in: context, sortIndex: context.nextDeckIndex())
            if offset == 0 { deck.folder = folder }
            let cards = deck.cards.sorted { $0.createdAt < $1.createdAt }
            // Walk the last 21 days (skipping a couple). Each day brings in one new card and
            // reviews whatever the scheduler says is due, so every studied day has activity.
            for daysAgo in stride(from: 21, through: 0, by: -1) where daysAgo != 9 && daysAgo != 15 {
                guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: now) else { continue }
                let start = calendar.date(bySettingHour: 8 + offset * 3, minute: 20, second: 0, of: day) ?? day
                for (index, card) in cards.enumerated() where index <= 21 - daysAgo {
                    let at = start.addingTimeInterval(Double(index) * 40)
                    guard at <= now, card.isDue(before: at.addingTimeInterval(1)) else { continue }
                    let grade: Grade = (index + daysAgo) % 5 == 0 ? .notQuite : .gotIt
                    card.reviewState = Scheduler.review(card.reviewState, grade: grade, algorithm: deck.algorithm, now: at)
                    card.lastReviewed = at
                    card.lastGradeRaw = grade.rawValue
                    context.insert(ReviewLog(date: at, grade: grade, cardID: card.id, deckID: deck.id))
                }
            }
        }
    }

    /// Deletes every stored object one by one. Batch `delete(model:)` fails on models with
    /// relationships (a card's deck, a deck's folder), so it would leave decks behind.
    static func deleteAll(in context: ModelContext) {
        deleteEach(ReviewLog.self, in: context)
        deleteEach(Card.self, in: context)
        deleteEach(Deck.self, in: context)
        deleteEach(Folder.self, in: context)
        try? context.save()
    }

    private static func deleteEach<Model: PersistentModel>(_ type: Model.Type, in context: ModelContext) {
        let all = (try? context.fetch(FetchDescriptor<Model>())) ?? []
        for object in all { context.delete(object) }
    }
}
