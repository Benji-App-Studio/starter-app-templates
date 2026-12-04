import Foundation

/// The person as onboarding described them, read from `AppModel.answers`. Profile edits write the
/// same answer keys, so onboarding and the app never disagree. Weights and heights are metric inside.
nonisolated struct Profile: Equatable {
    let name: String
    let gender: String
    let birthday: Date
    let heightCm: Double
    let startWeightKg: Double
    let targetKg: Double
    let usesMetric: Bool
    let activity: String
    let level: String
    let experience: String
    /// Minutes after midnight.
    let eatStart: Int
    let eatEnd: Int
    let waterGoalMl: Int
    let mealsPerDay: Int
    let goals: Set<String>
    let isPregnantOrNursing: Bool

    init(answers: [String: String]) {
        name = answers[Profile.Key.name]?.trimmingCharacters(in: .whitespaces).nilIfEmpty ?? "You"
        gender = answers[Profile.Key.gender] ?? "female"
        birthday = answers[Profile.Key.birthday].flatMap(Profile.dateFormatter.date(from:)) ?? Profile.defaultBirthday
        heightCm = answers[Profile.Key.height].flatMap(Double.init) ?? 168
        startWeightKg = answers[Profile.Key.weight].flatMap(Double.init) ?? 72
        targetKg = answers[Profile.Key.target].flatMap(Double.init) ?? 65
        usesMetric = answers[Profile.Key.units] != "imperial"
        activity = answers["activity"] ?? "sometimes"
        level = answers["level"] ?? "beginner"
        experience = answers["experience"] ?? "curious"
        eatStart = answers[Profile.Key.eatStart].flatMap(Int.init) ?? 8 * 60
        eatEnd = answers[Profile.Key.eatEnd].flatMap(Int.init) ?? 20 * 60
        waterGoalMl = switch answers["water"] {
        case "few": 1500
        case "some": 2000
        case "lots": 2500
        default: 2000
        }
        mealsPerDay = answers["meals"].flatMap(Int.init) ?? 3
        goals = Set((answers["goals"] ?? "").split(separator: ",").map(String.init))
        let pregnancy = answers["pregnancy"]
        isPregnantOrNursing = pregnancy == "pregnant" || pregnancy == "nursing"
    }

    var age: Int {
        Calendar.current.dateComponents([.year], from: birthday, to: .now).year ?? 30
    }

    /// A daily step goal that grows with the activity answer.
    var stepGoal: Int {
        switch activity {
        case "low": 6000
        case "sometimes": 8000
        case "most": 10000
        case "athlete": 12000
        default: 8000
        }
    }

    var activityFactor: Double {
        switch activity {
        case "low": 1.2
        case "sometimes": 1.375
        case "most": 1.55
        case "athlete": 1.725
        default: 1.375
        }
    }

    /// The stored answer keys this struct reads. Onboarding and Profile edits write them.
    enum Key {
        static let name = "name"
        static let gender = "gender"
        static let birthday = "birthday"
        static let height = "heightCm"
        static let weight = "weightKg"
        static let target = "targetKg"
        static let units = "units"
        static let eatStart = "eatStart"
        static let eatEnd = "eatEnd"
    }

    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static let defaultBirthday = Calendar.current.date(from: DateComponents(year: 1995, month: 6, day: 15)) ?? .now
}
