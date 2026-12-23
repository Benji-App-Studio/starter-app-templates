import Foundation

enum LibraryCategory: String, CaseIterable, Identifiable {
    case languages = "Languages"
    case geography = "Geography"
    case science = "Science"

    var id: String { rawValue }
}
