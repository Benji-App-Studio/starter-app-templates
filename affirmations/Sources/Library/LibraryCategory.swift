import Foundation

/// A topic in the library. The ids match `category` in `affirmations.json`.
struct LibraryCategory: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let section: LibrarySection
    /// Free topics are open to everyone; the rest need Premium.
    var isFree = false

    /// The painted tile in the asset catalog.
    var tileImage: String { "tile-\(id)" }

    /// The eight topics offered in onboarding and in Content preferences. All free.
    static let topics: [LibraryCategory] = [
        LibraryCategory(id: "stress-anxiety", title: "Stress & anxiety", section: .popular, isFree: true),
        LibraryCategory(id: "gratitude", title: "Being thankful", section: .popular, isFree: true),
        LibraryCategory(id: "love", title: "Love", section: .relationships, isFree: true),
        LibraryCategory(id: "self-love", title: "Loving myself", section: .popular, isFree: true),
        LibraryCategory(id: "body", title: "Loving my body", section: .body, isFree: true),
        LibraryCategory(id: "positive-thinking", title: "Positive thinking", section: .popular, isFree: true),
        LibraryCategory(id: "happiness", title: "Happiness", section: .popular, isFree: true),
        LibraryCategory(id: "growth", title: "Personal growth", section: .growth, isFree: true),
    ]

    static let premium: [LibraryCategory] = [
        LibraryCategory(id: "confidence", title: "Confidence", section: .popular),
        LibraryCategory(id: "health", title: "Health & healing", section: .body),
        LibraryCategory(id: "rest", title: "Rest & sleep", section: .body),
        LibraryCategory(id: "single", title: "Happily single", section: .relationships),
        LibraryCategory(id: "heartbreak", title: "Healing a broken heart", section: .relationships),
        LibraryCategory(id: "friendship", title: "Friendship", section: .relationships),
        LibraryCategory(id: "family", title: "Family", section: .relationships),
        LibraryCategory(id: "goals", title: "Goals & focus", section: .growth),
        LibraryCategory(id: "work", title: "Work & study", section: .growth),
        LibraryCategory(id: "abundance", title: "Money & abundance", section: .growth),
        LibraryCategory(id: "hard-days", title: "Hard days", section: .hardDays),
        LibraryCategory(id: "letting-go", title: "Letting go", section: .hardDays),
        LibraryCategory(id: "acceptance", title: "Self-acceptance", section: .hardDays),
        LibraryCategory(id: "faith", title: "Faith", section: .spirit),
        LibraryCategory(id: "spiritual", title: "Spirituality", section: .spirit),
        LibraryCategory(id: "zodiac", title: "Your sign", section: .spirit),
        LibraryCategory(id: "morning", title: "Morning", section: .moments),
        LibraryCategory(id: "night", title: "Night", section: .moments),
    ]

    static let all: [LibraryCategory] = topics + premium

    static func with(id: String) -> LibraryCategory? {
        all.first { $0.id == id }
    }

    static func inSection(_ section: LibrarySection) -> [LibraryCategory] {
        all.filter { $0.section == section }
    }
}

enum LibrarySection: String, CaseIterable, Identifiable, Sendable {
    case popular, body, relationships, growth, hardDays, spirit, moments

    var id: String { rawValue }

    var title: String {
        switch self {
        case .popular: "Most popular"
        case .body: "Body & health"
        case .relationships: "Relationships"
        case .growth: "Growth"
        case .hardDays: "Hard days"
        case .spirit: "Spirit"
        case .moments: "Moments"
        }
    }
}
