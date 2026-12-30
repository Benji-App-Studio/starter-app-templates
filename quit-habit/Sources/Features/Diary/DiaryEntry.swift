import Foundation

/// One entry on the Diary timeline. It keeps the logged row, so the card and the detail page read
/// the real values.
struct DiaryEntry: Identifiable, Hashable {
    enum Source {
        case checkIn(CheckIn)
        case craving(CravingLog)
        case slip(Slip)
        case memory(Memory)
        case challenge(Challenge)
        case trophy(Trophy)
        case breath(BreathSession)
        case post(CirclePost)
        /// The day the person joined: always the oldest entry.
        case firstDay
    }

    let id: String
    let date: Date
    let source: Source
    /// For challenge budgets.
    let currencyCode: String

    static func == (lhs: DiaryEntry, rhs: DiaryEntry) -> Bool {
        lhs.id == rhs.id && lhs.date == rhs.date && lhs.currencyCode == rhs.currencyCode
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
