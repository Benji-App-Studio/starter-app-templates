import Foundation
import SwiftData

/// What a person studies: one deck, a folder, or everything that belongs in today.
enum StudyScope {
    case deck(Deck), folder(Folder), today

    /// The next cards, or an empty list when nothing is left for today.
    func nextCards(in context: ModelContext, goal: Int) -> [Card] {
        switch self {
        case .deck(let deck):
            let cards = TodayPlan.cards(from: [deck], newLimit: goal)
            return deck.shuffle ? cards.shuffled() : cards
        case .folder(let folder):
            return TodayPlan.cards(from: folder.liveDecks, newLimit: goal)
        case .today:
            let live = FetchDescriptor<Deck>(predicate: #Predicate { !$0.isArchived }, sortBy: [SortDescriptor(\.sortIndex)])
            return TodayPlan.cards(from: (try? context.fetch(live)) ?? [], newLimit: goal)
        }
    }
}
