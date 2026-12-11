import Foundation

/// One round: the shared runner and the game's own engine, made together and replaced together on
/// Restart.
struct GameSession {
    let runner: GameRunner
    let board: ActiveGame

    init(game: GameKind, best: Int, showHowTo: Bool = true) {
        let runner = GameRunner(game: game, best: best, showHowTo: showHowTo)
        self.runner = runner
        board = ActiveGame.make(game, runner: runner)
    }
}
