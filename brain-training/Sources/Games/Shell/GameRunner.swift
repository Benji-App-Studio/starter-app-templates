import Foundation
import Observation

/// Everything the shell shares across the six games: phase, clock or hearts, score, level and the
/// answer tally. Each game's own engine reports answers here. The clock is worked out from a
/// deadline, not counted down, so a pause or a slow frame never changes the time.
@Observable
final class GameRunner {
    let game: GameKind
    let target: Int

    private(set) var phase: GamePhase = .howTo
    /// Where the pause menu returns to.
    private var phaseBeforePause: GamePhase = .playing
    private(set) var score = 0
    private(set) var correct = 0
    private(set) var incorrect = 0
    private(set) var level = 1
    private(set) var streak = 0
    private(set) var lives: Int
    /// Seconds left on the clock; nil for games without one.
    private(set) var remaining: Double?
    private(set) var feedback: AnswerFeedback?
    /// The countdown digit before play starts: 3, 2, 1.
    private(set) var countdown = 3
    /// The how-to card opened from the pause menu goes back to the pause menu.
    private(set) var howToFromPause = false

    private var deadline: Date?

    init(game: GameKind, best: Int, showHowTo: Bool = true) {
        self.game = game
        target = game.target(after: best)
        phase = showHowTo ? .howTo : .target
        lives = game.lives ?? 0
        remaining = game.seconds.map(Double.init)
    }

    var answers: Int { correct + incorrect }
    var accuracy: Double { answers == 0 ? 0 : Double(correct) / Double(answers) }
    var reachedTarget: Bool { score >= target }
    var isPlaying: Bool { phase == .playing }
    /// Whole seconds for the clock pill.
    var secondsLeft: Int { Int((remaining ?? 0).rounded(.up)) }
    var isLowOnTime: Bool { (remaining ?? .infinity) <= 10 }

    // MARK: Phases

    func dismissHowTo() {
        if howToFromPause {
            howToFromPause = false
            phase = .paused
        } else {
            phase = .target
        }
    }

    func startCountdown() {
        countdown = 3
        phase = .countdown
    }

    /// Called once a second during the countdown; play starts after 1.
    func countdownTick() {
        guard phase == .countdown else { return }
        if countdown > 1 {
            countdown -= 1
        } else {
            begin()
        }
    }

    private func begin(now: Date = .now) {
        if let remaining { deadline = now.addingTimeInterval(remaining) }
        phase = .playing
    }

    /// Called about ten times a second while playing.
    func tick(now: Date = .now) {
        guard phase == .playing, let deadline else { return }
        remaining = max(0, deadline.timeIntervalSince(now))
        if remaining == 0 { end() }
    }

    func pause() {
        guard phase == .playing || phase == .countdown else { return }
        if let deadline { remaining = max(0, deadline.timeIntervalSinceNow) }
        deadline = nil
        phaseBeforePause = phase
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        if phaseBeforePause == .countdown {
            startCountdown()
        } else {
            begin()
        }
    }

    func showHowToFromPause() {
        howToFromPause = true
        phase = .howTo
    }

    /// Ends the round: the end card, then results.
    func end() {
        guard phase == .playing || phase == .paused else { return }
        deadline = nil
        phase = .ended
    }

    func showResults() {
        phase = .results
    }

    // MARK: Answers

    /// A right answer worth `points` (before any streak bonus the game adds itself).
    func scoreCorrect(points: Int) {
        guard phase == .playing else { return }
        correct += 1
        streak += 1
        score += points
        feedback = AnswerFeedback(isCorrect: true, points: points)
    }

    /// Points that are not an answer (a cleared-level bonus): score only, no tally.
    func addBonus(_ points: Int) {
        guard phase == .playing else { return }
        score += points
    }

    func scoreWrong() {
        guard phase == .playing else { return }
        incorrect += 1
        streak = 0
        feedback = AnswerFeedback(isCorrect: false, points: 0)
    }

    /// Hearts games: a wrong answer also costs a heart, and the last heart ends the round.
    func loseLife() {
        guard phase == .playing, lives > 0 else { return }
        lives -= 1
        if lives == 0 { end() }
    }

    func levelUp(to newLevel: Int) {
        level = max(level, newLevel)
    }
}
