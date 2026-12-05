import Foundation

/// What the onboarding answers say about the person. Every screen reads this, never the raw keys.
struct Profile: Equatable {
    enum Key {
        static let lookYounger = "lookYounger"
        static let areas = "areas"
        static let goal = "goal"
        static let skinType = "skinType"
        static let makeup = "makeup"
        static let wrinkles = "wrinkles"
        static let concerns = "concerns"
        static let routine = "routine"
        static let name = "name"
        static let age = "age"
        static let gender = "gender"
    }

    let name: String
    let age: Int?
    let goal: TrainingGoal
    /// In the fixed face order, never empty: with nothing picked the plan covers every area.
    let areas: [FaceArea]

    init(answers: [String: String]) {
        let trimmed = (answers[Key.name] ?? "").trimmingCharacters(in: .whitespaces)
        name = trimmed.isEmpty ? "Your" : trimmed
        age = answers[Key.age].flatMap(Int.init)
        goal = TrainingGoal(rawValue: answers[Key.goal] ?? "") ?? .other
        let picked = Set((answers[Key.areas] ?? "").split(separator: ",").compactMap { FaceArea(rawValue: String($0)) })
        areas = picked.isEmpty ? FaceArea.allCases : FaceArea.allCases.filter(picked.contains)
    }

    var hasName: Bool { name != "Your" }
    /// "Julia's" or "Your".
    var possessive: String { hasName ? "\(name)'s" : "Your" }
    var displayName: String { hasName ? name : "Friend" }
}
