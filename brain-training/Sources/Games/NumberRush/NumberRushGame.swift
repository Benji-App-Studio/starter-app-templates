import Foundation
import Observation

/// Number Rush (maths). Solve the sum, tap the answer. Every four right answers raise the level, up
/// to eight. Ends when the clock runs out.
@Observable
final class NumberRushGame {
    private let runner: GameRunner
    private(set) var problem: MathProblem
    private(set) var problemID = 0

    init(runner: GameRunner) {
        self.runner = runner
        problem = MathProblem.make(level: 1)
    }

    func pick(_ value: Int) {
        guard runner.isPlaying else { return }
        if value == problem.answer {
            runner.scoreCorrect(points: 10 * runner.level)
            if runner.correct.isMultiple(of: 4) { runner.levelUp(to: min(8, runner.level + 1)) }
        } else {
            runner.scoreWrong()
        }
        problem = MathProblem.make(level: runner.level)
        problemID += 1
    }
}
