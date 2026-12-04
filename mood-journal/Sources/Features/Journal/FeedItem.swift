import Foundation

/// A mood card or a guided entry in the journal feed.
enum FeedItem: Identifiable {
    case mood(CheckIn)
    case journal(JournalEntry)

    var id: UUID {
        switch self {
        case .mood(let checkIn): checkIn.id
        case .journal(let entry): entry.id
        }
    }

    var date: Date {
        switch self {
        case .mood(let checkIn): checkIn.date
        case .journal(let entry): entry.date
        }
    }

    /// Both kinds merged, newest first, in day groups.
    static func grouped(checkIns: [CheckIn], journals: [JournalEntry]) -> [(day: Date, items: [FeedItem])] {
        let items = (checkIns.map(FeedItem.mood) + journals.map(FeedItem.journal)).sorted { $0.date > $1.date }
        let byDay = Dictionary(grouping: items) { DayMath.start($0.date) }
        return byDay.keys.sorted(by: >).map { (day: $0, items: byDay[$0] ?? []) }
    }
}
