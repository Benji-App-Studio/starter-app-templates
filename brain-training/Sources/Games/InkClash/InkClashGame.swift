import Foundation
import Observation

/// Ink Clash (attention). A colour word painted in an ink: does the word name its own ink? Tap
/// Yes or No. Purple, then orange join as the level rises, and the word changes more often than
/// the ink. Ends when the clock runs out.
@Observable
final class InkClashGame {
    private let runner: GameRunner
    private(set) var word: InkColor = .red
    private(set) var ink: InkColor = .blue
    private(set) var cardID = 0

    init(runner: GameRunner) {
        self.runner = runner
        deal()
    }

    private var palette: [InkColor] {
        Array(InkColor.allCases.prefix(min(InkColor.allCases.count, 3 + runner.level)))
    }

    var matches: Bool { word == ink }

    func answer(_ yes: Bool) {
        guard runner.isPlaying else { return }
        if yes == matches {
            runner.scoreCorrect(points: 10 * runner.level)
            if runner.correct.isMultiple(of: 6) { runner.levelUp(to: runner.level + 1) }
        } else {
            runner.scoreWrong()
        }
        deal()
    }

    /// Half the cards match. A mismatch never reuses the last word, so each card is fresh.
    private func deal() {
        let colors = palette
        let newWord = colors.filter { $0 != word || colors.count < 2 }.randomElement() ?? .red
        word = newWord
        ink = Bool.random() ? newWord : colors.filter { $0 != newWord }.randomElement() ?? .blue
        cardID += 1
    }
}
