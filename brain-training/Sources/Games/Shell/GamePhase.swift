import Foundation

/// Where a round is: the how-to card, the target, the 3-2-1, play, the pause menu, the end card,
/// then results.
enum GamePhase: Hashable {
    case howTo, target, countdown, playing, paused, ended, results
}
