import Foundation

/// A trophy opened from the grid, won or not.
struct TrophyShowcase: Identifiable {
    let trophy: Trophy
    let date: Date?
    var id: String { trophy.rawValue }
}
