import Foundation

/// The pill tabs at the top of My Library.
enum LibraryTab: String, CaseIterable, Identifiable {
    case favorites = "Favorites"
    case recent = "Recently played"
    case mixes = "Mixes"

    var id: String { rawValue }
}
