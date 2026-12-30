import Foundation

/// A trophy with the day it was won.
nonisolated struct TrophyWin: Hashable, Identifiable, Sendable {
    let trophy: Trophy
    let date: Date

    var id: String { trophy.rawValue }
}
