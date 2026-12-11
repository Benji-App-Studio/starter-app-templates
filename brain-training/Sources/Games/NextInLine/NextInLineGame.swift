import Foundation
import Observation

/// Next in Line (logic). Find the rule in a row of numbers and pick what comes next. Rules grow
/// from steps to doubling, alternating steps, squares, growing gaps, adding the last two and two
/// rows woven together; the level rises every three right answers. Ends when the clock runs out.
@Observable
final class NextInLineGame {
    private let runner: GameRunner
    private(set) var sequence: NumberSequence
    private(set) var sequenceID = 0

    init(runner: GameRunner) {
        self.runner = runner
        sequence = NumberSequence.make(level: 1)
    }

    func pick(_ value: Int) {
        guard runner.isPlaying else { return }
        if value == sequence.answer {
            runner.scoreCorrect(points: 10 * runner.level)
            if runner.correct.isMultiple(of: 3) { runner.levelUp(to: min(8, runner.level + 1)) }
        } else {
            runner.scoreWrong()
        }
        sequence = NumberSequence.make(level: runner.level)
        sequenceID += 1
    }
}
