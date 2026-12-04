import Foundation

/// Every test and quiz, and how the Tests tab groups them. Add a test by writing its definition
/// file and listing it here.
enum TestCatalog {
    static let all: [TestDefinition] = [
        PersonalityTest.definition, ChildhoodTest.definition, LoveLanguageTest.definition,
        FocusTest.definition, OverwhelmTest.definition, BodyImageTest.definition,
        SelfEsteemTest.definition, AttachmentTest.definition,
        SeasonQuiz.definition, CalmPlaceQuiz.definition, SuperpowerQuiz.definition, PlantQuiz.definition,
    ]

    static let mostPopular = ["personality", "love", "attachment", "body"]
    static let explore = ["childhood", "focus", "overwhelm", "esteem"]

    static var tests: [TestDefinition] { all.filter { $0.kind == .test } }
    static var quizzes: [TestDefinition] { all.filter { $0.kind == .quiz } }

    static func test(_ id: String) -> TestDefinition? { all.first { $0.id == id } }

    static func tests(_ ids: [String]) -> [TestDefinition] { ids.compactMap(test) }

    /// A different test leads the tab each day.
    static func featured(on date: Date = .now) -> TestDefinition {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return tests[day % tests.count]
    }

    static let searchKeywords = "Popular keywords: personality, love, focus, stress, childhood…"
    static let disclaimer = "A reflection to learn about yourself, not a diagnosis."
}
