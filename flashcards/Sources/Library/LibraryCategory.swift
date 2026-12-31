import Foundation

enum LibraryCategory: String, CaseIterable, Identifiable {
    case languages = "Languages"
    case geography = "Geography"
    case science = "Science"
    case exams = "Exams"

    var id: String { rawValue }
}
