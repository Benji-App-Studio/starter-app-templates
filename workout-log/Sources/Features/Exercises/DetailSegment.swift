import Foundation

/// The four pages of an exercise.
enum DetailSegment: String, CaseIterable, Identifiable {
    case about = "About"
    case rank = "Rank"
    case stats = "Stats"
    case history = "History"

    var id: String { rawValue }
}
