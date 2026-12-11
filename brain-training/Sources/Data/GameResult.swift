import Foundation
import SwiftData

/// One finished round of a mini-game. Rounds left with "Exit to home" are not saved.
@Model
final class GameResult {
    var gameID: String = ""
    var score: Int = 0
    var correct: Int = 0
    var incorrect: Int = 0
    /// The highest level reached in the round.
    var level: Int = 1
    var playedAt: Date = Date.now
    /// Played as part of the day's workout.
    var inWorkout: Bool = false
    /// The face picked on the results screen, 1 (meh) to 3 (loved it).
    var rating: Int?

    init(game: GameKind, score: Int, correct: Int, incorrect: Int, level: Int,
         playedAt: Date = .now, inWorkout: Bool = false) {
        gameID = game.rawValue
        self.score = score
        self.correct = correct
        self.incorrect = incorrect
        self.level = level
        self.playedAt = playedAt
        self.inWorkout = inWorkout
    }

    var game: GameKind? { GameKind(rawValue: gameID) }

    /// Correct answers out of all answers, 0...1.
    var accuracy: Double {
        let total = correct + incorrect
        return total == 0 ? 0 : Double(correct) / Double(total)
    }
}
