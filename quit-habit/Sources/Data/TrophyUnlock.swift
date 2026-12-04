import Foundation
import SwiftData

/// A trophy the person has won, with the date. One row per trophy id.
@Model
final class TrophyUnlock {
    var trophyID: String
    var date: Date

    init(trophyID: String, date: Date = .now) {
        self.trophyID = trophyID
        self.date = date
    }

    var trophy: Trophy? { Trophy(rawValue: trophyID) }
}
