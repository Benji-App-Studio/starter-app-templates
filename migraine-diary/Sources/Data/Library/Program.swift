import Foundation

/// A short series of lessons about keeping the diary and using it. Written for this app; no
/// treatment advice.
struct Program: Identifiable, Hashable {
    enum Badge: String {
        case new = "New", popular = "Popular", plus = "Plus"
    }

    let id: String
    let title: String
    let summary: String
    let image: String
    let badge: Badge
    let needsPlus: Bool
    let learn: [String]
    let lessons: [Lesson]
}
