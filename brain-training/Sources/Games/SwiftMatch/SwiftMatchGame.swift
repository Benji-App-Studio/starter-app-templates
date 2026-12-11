import Foundation
import Observation

/// Swift Match (speed). A card shows, then each new card asks: exactly the same as the one before?
/// Answer fast; a streak multiplies points. Levels add shapes, then colours, so cards look alike
/// more often. Ends when the clock runs out.
@Observable
final class SwiftMatchGame {
    private let runner: GameRunner
    private(set) var previous: MatchCard?
    private(set) var current: MatchCard
    /// The first card only asks you to remember it.
    private(set) var isFirst = true
    private(set) var cardID = 0

    init(runner: GameRunner) {
        self.runner = runner
        current = MatchCard(shape: 0, color: 0)
        current = randomCard()
    }

    private var level: Int { runner.level }
    private var shapeCount: Int { min(MatchCard.shapes.count, 3 + level / 2) }
    private var colorCount: Int { level >= 3 ? min(MatchCard.colors.count, level - 1) : 1 }

    /// Points for a right answer: 10, times 1 to 5 as the streak grows.
    var multiplier: Int { min(5, 1 + runner.streak / 5) }

    private func randomCard() -> MatchCard {
        MatchCard(shape: Int.random(in: 0..<shapeCount), color: Int.random(in: 0..<colorCount))
    }

    func remembered() {
        guard isFirst, runner.isPlaying else { return }
        isFirst = false
        deal()
    }

    func answer(same: Bool) {
        guard !isFirst, runner.isPlaying, let previous else { return }
        if (previous == current) == same {
            runner.scoreCorrect(points: 10 * multiplier)
            if runner.correct.isMultiple(of: 5) { runner.levelUp(to: runner.level + 1) }
        } else {
            runner.scoreWrong()
        }
        deal()
    }

    /// Half the time the next card repeats the current one.
    private func deal() {
        previous = current
        current = Bool.random() ? current : randomCard()
        cardID += 1
    }
}
