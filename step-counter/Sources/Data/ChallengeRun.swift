import Foundation
import SwiftData

/// A personal challenge the person joined. Progress is worked out from `DayActivity`.
@Model
final class ChallengeRun {
    var challengeID: String
    /// Start of the first day that counts.
    var startDay: Date

    init(challengeID: String, startDay: Date) {
        self.challengeID = challengeID
        self.startDay = startDay
    }

    var challenge: Challenge? { ChallengeCatalog.challenge(id: challengeID) }
}
