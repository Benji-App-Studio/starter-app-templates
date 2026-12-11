import Foundation

/// The engine for whichever game is being played.
enum ActiveGame {
    case flashGrid(FlashGridGame)
    case swiftMatch(SwiftMatchGame)
    case inkClash(InkClashGame)
    case numberRush(NumberRushGame)
    case unscramble(UnscrambleGame)
    case nextInLine(NextInLineGame)

    static func make(_ game: GameKind, runner: GameRunner) -> ActiveGame {
        switch game {
        case .flashGrid: .flashGrid(FlashGridGame(runner: runner))
        case .swiftMatch: .swiftMatch(SwiftMatchGame(runner: runner))
        case .inkClash: .inkClash(InkClashGame(runner: runner))
        case .numberRush: .numberRush(NumberRushGame(runner: runner))
        case .unscramble: .unscramble(UnscrambleGame(runner: runner))
        case .nextInLine: .nextInLine(NextInLineGame(runner: runner))
        }
    }
}
