import Foundation

/// The chips over the commands grid.
enum CommandFilter: String, CaseIterable, Identifiable {
    case all, favorites, easy, medium, advanced, inProgress, mastered

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .favorites: "Favorites"
        case .easy: "Easy"
        case .medium: "Medium"
        case .advanced: "Advanced"
        case .inProgress: "In progress"
        case .mastered: "Mastered"
        }
    }
}
