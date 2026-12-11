import Foundation
import Observation

/// Flash Grid (memory). Some tiles light up, go dark, and you tap every one that was lit. Each
/// cleared level adds tiles and grows the grid; a wrong tap costs a heart and replays the level.
/// The round ends with no hearts left or after the last level.
@Observable
final class FlashGridGame {
    enum Stage: Equatable {
        /// The lit tiles are on show; taps are ignored.
        case showing
        /// Tap the tiles back.
        case recall
        /// A short pause after a level, showing what was right or missed.
        case reveal
    }

    /// Tiles lit per level, and the grid side for each.
    static let counts = [3, 4, 5, 5, 6, 7, 8, 7, 8, 9, 10, 11]
    static func side(for level: Int) -> Int { level <= 3 ? 3 : level <= 7 ? 4 : 5 }
    static var lastLevel: Int { counts.count }

    private let runner: GameRunner
    private(set) var level = 1
    private(set) var side = 3
    private(set) var lit: Set<Int> = []
    private(set) var found: Set<Int> = []
    /// The cell tapped wrongly this level, shown in red during the reveal.
    private(set) var miss: Int?
    private(set) var stage: Stage = .showing
    /// Bumps every new board so the view's timing task restarts.
    private(set) var round = 0

    init(runner: GameRunner) {
        self.runner = runner
        newBoard()
    }

    /// How long the lit tiles stay on show.
    var showSeconds: Double { 0.9 + 0.15 * Double(lit.count) }

    func newBoard() {
        side = Self.side(for: level)
        let count = Self.counts[min(level, Self.lastLevel) - 1]
        var cells = Set<Int>()
        while cells.count < count {
            cells.insert(Int.random(in: 0..<(side * side)))
        }
        lit = cells
        found = []
        miss = nil
        stage = .showing
        round += 1
    }

    func startRecall() {
        guard stage == .showing else { return }
        stage = .recall
    }

    func tap(_ cell: Int) {
        guard stage == .recall, runner.isPlaying, !found.contains(cell) else { return }
        if lit.contains(cell) {
            found.insert(cell)
            runner.scoreCorrect(points: 10 * level)
            if found == lit { clearLevel() }
        } else {
            miss = cell
            runner.scoreWrong()
            runner.loseLife()
            stage = .reveal
        }
    }

    private func clearLevel() {
        runner.scoreCorrect(points: 20 * level)
        stage = .reveal
        if level == Self.lastLevel {
            runner.end()
        } else {
            level += 1
            runner.levelUp(to: level)
        }
    }

    /// After the reveal pause: the next board (a new level, or the same level after a miss).
    func next() {
        guard stage == .reveal, runner.isPlaying else { return }
        newBoard()
    }
}
