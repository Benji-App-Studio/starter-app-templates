import Foundation

/// The chips over a course grid.
enum CatalogFilter: String, CaseIterable, Identifiable {
    case all, favorites, inProgress, completed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .favorites: "Favorites"
        case .inProgress: "In progress"
        case .completed: "Completed"
        }
    }
}
