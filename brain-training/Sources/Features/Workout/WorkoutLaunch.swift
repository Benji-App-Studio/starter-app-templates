import Foundation

/// A workout about to be played: its games and where to start.
struct WorkoutLaunch: Identifiable {
    let id = UUID()
    let games: [GameKind]
    let start: Int
}
