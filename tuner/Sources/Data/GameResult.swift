import Foundation
import SwiftData

/// One finished level of the chord memory game.
@Model
final class GameResult {
    var setID: Int
    var level: Int
    var correct: Int
    var total: Int
    /// 0 to 3.
    var stars: Int
    var playedAt: Date

    init(setID: Int, level: Int, correct: Int, total: Int, stars: Int, playedAt: Date = .now) {
        self.setID = setID
        self.level = level
        self.correct = correct
        self.total = total
        self.stars = stars
        self.playedAt = playedAt
    }
}
