import Foundation

enum ArticleCategory: String, CaseIterable, Identifiable, Sendable {
    case basics = "Basics"
    case technique = "Technique"
    case lifestyle = "Lifestyle"

    var id: String { rawValue }
}
