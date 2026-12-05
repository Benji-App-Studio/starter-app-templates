import Foundation
import SwiftData

/// One answer. Streaks, the activity calendar and the daily goal are counted from these.
@Model
final class ReviewLog {
    var date: Date
    var gradeRaw: Int
    var cardID: UUID
    var deckID: UUID

    init(date: Date, grade: Grade, cardID: UUID, deckID: UUID) {
        self.date = date
        gradeRaw = grade.rawValue
        self.cardID = cardID
        self.deckID = deckID
    }
}
