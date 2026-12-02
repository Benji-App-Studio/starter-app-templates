import Foundation
import SwiftData

/// One night: the stretch the mix played, and how the night went if the person said.
@Model
final class NightSession {
    var startedAt: Date
    var endedAt: Date
    var timerMinutes: Int?
    var soundsData: Data
    var ratingValue: String?

    init(startedAt: Date, endedAt: Date, timerMinutes: Int?, sounds: [MixSound], rating: Rating? = nil) {
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.timerMinutes = timerMinutes
        self.soundsData = MixSound.encode(sounds)
        self.ratingValue = rating?.rawValue
    }

    var sounds: [MixSound] {
        MixSound.decode(soundsData)
    }

    var rating: Rating? {
        get { ratingValue.flatMap(Rating.init(rawValue:)) }
        set { ratingValue = newValue?.rawValue }
    }

    var duration: TimeInterval {
        endedAt.timeIntervalSince(startedAt)
    }
}
