import Foundation
import SwiftData

/// One run of the breath test: how long a single slow breath out lasted.
@Model
final class BreathTest {
    var date: Date
    var seconds: Double

    init(date: Date, seconds: Double) {
        self.date = date
        self.seconds = seconds
    }

    var score: Int { BreathScore.score(seconds: seconds) }
}
