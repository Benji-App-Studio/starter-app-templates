import Foundation
import Observation

/// Unscramble (words). Tap the jumbled letters in order to spell a word. Any real word from the
/// list that uses every letter counts. Words grow from 3 to 7 letters, one step every three right
/// answers. Skip counts as a miss. Ends when the clock runs out.
@Observable
final class UnscrambleGame {
    private let runner: GameRunner
    private(set) var word = ""
    private(set) var pool: [LetterTile] = []
    private(set) var picked: [LetterTile] = []
    private(set) var wordID = 0
    /// Bumps on a wrong spelling, so the answer row can shake.
    private(set) var wrongTries = 0

    init(runner: GameRunner) {
        self.runner = runner
        deal()
    }

    var length: Int { min(WordList.longest, WordList.shortest + (runner.level - 1)) }
    var answerText: String { String(picked.map(\.letter)) }

    func pick(_ tile: LetterTile) {
        guard runner.isPlaying, let index = pool.firstIndex(of: tile) else { return }
        pool.remove(at: index)
        picked.append(tile)
        if pool.isEmpty { check() }
    }

    /// Tapping a letter in the answer sends it and every letter after it back.
    func unpick(_ tile: LetterTile) {
        guard let index = picked.firstIndex(of: tile) else { return }
        let back = picked[index...]
        pool.append(contentsOf: back)
        picked.removeSubrange(index...)
    }

    func clear() {
        pool.append(contentsOf: picked)
        picked = []
    }

    func skip() {
        guard runner.isPlaying else { return }
        runner.scoreWrong()
        deal()
    }

    private func check() {
        if WordList.anagrams(of: word).contains(answerText) {
            runner.scoreCorrect(points: 10 * word.count)
            if runner.correct.isMultiple(of: 3) { runner.levelUp(to: runner.level + 1) }
            deal()
        } else {
            runner.scoreWrong()
            wrongTries += 1
            clear()
        }
    }

    /// A new word, jumbled so the jumble never spells any accepted answer.
    private func deal() {
        word = WordList.random(length: length)
        let answers = WordList.anagrams(of: word)
        var letters = Array(word)
        repeat {
            letters.shuffle()
        } while (answers.contains(String(letters)) || WordList.neverShow.contains(String(letters))) && Set(letters).count > 1
        pool = letters.enumerated().map { LetterTile(id: $0.offset, letter: $0.element) }
        picked = []
        wordID += 1
    }
}
