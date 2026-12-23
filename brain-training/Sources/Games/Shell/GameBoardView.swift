import SwiftUI

/// Shows the right game for the session. A view builder switch, so each game keeps its own type.
struct GameBoardView: View {
    let board: ActiveGame
    let isActive: Bool

    var body: some View {
        switch board {
        case .flashGrid(let game):
            FlashGridBoard(game: game, isActive: isActive)
                .boardPanel()
        case .swiftMatch(let game):
            SwiftMatchView(game: game, isActive: isActive)
        case .inkClash(let game):
            InkClashView(game: game, isActive: isActive)
        case .numberRush(let game):
            NumberRushView(game: game, isActive: isActive)
        case .unscramble(let game):
            UnscrambleView(game: game, isActive: isActive)
        case .nextInLine(let game):
            NextInLineView(game: game, isActive: isActive)
        }
    }
}
