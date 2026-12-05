import Foundation

/// The dog as onboarding described it, read from `AppModel.answers`. Profile edits write the same
/// answer keys, so onboarding and the app never disagree.
nonisolated struct DogProfile: Equatable, Sendable {
    let name: String
    let gender: String
    let age: String
    let breed: String
    let fromShelter: Bool
    let birthday: Date?
    /// Commands the dog already knows, from "Command skills". They start as mastered.
    let knownCommands: Set<String>
    /// Behaviour the owner wants help with, from "Training goals".
    let issues: Set<String>
    let dailyTime: String
    let role: String

    init(answers: [String: String]) {
        name = answers[Key.name]?.trimmingCharacters(in: .whitespaces).nilIfEmpty ?? "Your pup"
        gender = answers[Key.gender] ?? "boy"
        age = answers[Key.age] ?? "young"
        breed = answers[Key.breed]?.nilIfEmpty ?? "Mixed breed"
        fromShelter = answers[Key.shelter] == "yes"
        birthday = answers[Key.birthday].flatMap(DogProfile.dateFormatter.date(from:))
        let known = (answers[Key.commandsBasic] ?? "") + "," + (answers[Key.commandsMore] ?? "")
        knownCommands = Set(known.split(separator: ",").map(String.init)).subtracting(["none"])
        issues = Set((answers[Key.issues] ?? "").split(separator: ",").map(String.init)).subtracting(["none"])
        dailyTime = answers[Key.dailyTime] ?? "short"
        role = answers[Key.role] ?? "friend"
    }

    /// "she" or "he", for copy such as "Is she from a shelter?".
    var pronoun: String { gender == "girl" ? "she" : "he" }
    var possessive: String { gender == "girl" ? "her" : "his" }

    /// Plan steps a day, from the daily time answer.
    var dailyGoal: Int {
        switch dailyTime {
        case "tiny": 1
        case "short": 2
        case "medium": 3
        case "long": 4
        default: 2
        }
    }

    /// "1 year 4 months", from the birthday when it is set, otherwise the onboarding age bracket.
    var ageText: String {
        guard let birthday else { return ageBracket }
        let parts = Calendar.current.dateComponents([.year, .month], from: birthday, to: .now)
        let years = parts.year ?? 0
        let months = parts.month ?? 0
        if years == 0 { return months == 1 ? "1 month" : "\(months) months" }
        let yearText = years == 1 ? "1 year" : "\(years) years"
        return months == 0 ? yearText : "\(yearText) \(months) mo"
    }

    /// The onboarding age answer in words.
    var ageBracket: String {
        switch age {
        case "puppy": "Under 6 months"
        case "young": "6 to 12 months"
        case "adolescent": "1 to 2 years"
        case "adult": "2 to 7 years"
        default: "Over 7 years"
        }
    }

    /// "Good girl" or "Good boy", for the passport.
    var goodTitle: String { gender == "girl" ? "Good girl" : "Good boy" }

    /// The stored answer keys. Onboarding and the profile editor write them.
    enum Key {
        static let name = "name"
        static let gender = "gender"
        static let age = "age"
        static let breed = "breed"
        static let shelter = "shelter"
        static let birthday = "birthday"
        static let commandsBasic = "commandsBasic"
        static let commandsMore = "commandsMore"
        static let issues = "issues"
        static let dailyTime = "dailyTime"
        static let role = "role"
    }

    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
