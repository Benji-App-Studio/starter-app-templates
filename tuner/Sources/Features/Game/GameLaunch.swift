import Foundation

/// A level of a chord set to play full screen.
struct GameLaunch: Identifiable, Hashable {
    let set: ChordSet
    let level: GameLevel

    var id: String { Progress.levelKey(set: set.id, level: level.index) }
}
