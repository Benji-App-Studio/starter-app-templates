import Foundation

/// The person as they described themself, read from `AppModel.answers`. What was not answered is nil: the app asks for it
/// where it is needed, and never makes a number up. Weights and heights are metric inside.
nonisolated struct Profile: Equatable {
    /// Empty when no name was given.
    let name: String
    let gender: String?
    let birthday: Date?
    let heightCm: Double?
    let startWeightKg: Double?
    private let savedTargetKg: Double?
    let usesMetric: Bool
    let activity: String
    /// Minutes after midnight.
    let eatStart: Int
    let eatEnd: Int
    let waterGoalMl: Int
    let keepsMeals: Bool
    let keepsWeight: Bool
    private let concerns: Set<String>
    private let isPregnantOrNursing: Bool

    init(answers: [String: String]) {
        name = answers[Key.name]?.trimmingCharacters(in: .whitespaces) ?? ""
        gender = answers[Key.gender]
        birthday = answers[Key.birthday].flatMap(Profile.date(from:))
        heightCm = answers[Key.height].flatMap(Double.init)
        startWeightKg = answers[Key.weight].flatMap(Double.init)
        savedTargetKg = answers[Key.target].flatMap(Double.init)
        usesMetric = answers[Key.units].map { $0 != "imperial" } ?? (Locale.current.measurementSystem == .metric)
        activity = answers[Key.activity] ?? "sometimes"
        eatStart = answers[Key.eatStart].flatMap(Int.init) ?? 8 * 60
        eatEnd = answers[Key.eatEnd].flatMap(Int.init) ?? 20 * 60
        waterGoalMl = switch answers["water"] {
        case "few": 1500
        case "lots": 2500
        default: 2000
        }
        // An older version asked for everything: who has no answer here keeps both.
        let keeps = answers[Key.keeps].map { Set($0.split(separator: ",").map(String.init)) }
        keepsMeals = keeps?.contains("meals") ?? true
        keepsWeight = keeps?.contains("weight") ?? true
        concerns = Set((answers[Key.concerns] ?? "").split(separator: ",").map(String.init))
        isPregnantOrNursing = ["pregnant", "nursing"].contains(answers[Key.pregnancy] ?? "")
    }

    var age: Int? {
        birthday.flatMap { Calendar.current.dateComponents([.year], from: $0, to: .now).year }
    }

    /// Something was answered that needs a doctor before a long fast.
    var needsCare: Bool {
        isPregnantOrNursing || (age ?? 30) < 18 || !concerns.isDisjoint(with: CareConfig.concerns.map(\.id))
    }

    var longestHours: Int { needsCare ? CareConfig.longestHours : 23 }

    /// The lowest weight that is still in the healthy range for this height (a body mass index of 18.5).
    var lowestTargetKg: Double? { heightCm.map { 18.5 * pow($0 / 100, 2) } }

    /// The weight someone wants to reach. Nil with care, and when it is under the healthy range.
    var targetKg: Double? {
        guard !needsCare, let savedTargetKg else { return nil }
        if let lowestTargetKg, savedTargetKg < lowestTargetKg - 0.05 { return nil }
        return savedTargetKg
    }

    /// The stored answer keys this struct reads.
    enum Key {
        static let name = "name"
        static let gender = "gender"
        static let birthday = "birthday"
        static let height = "heightCm"
        static let weight = "weightKg"
        static let target = "targetKg"
        static let units = "units"
        static let activity = "activity"
        static let eatStart = "eatStart"
        static let eatEnd = "eatEnd"
        static let experience = "experience"
        static let concerns = "concerns"
        static let pregnancy = "pregnancy"
        /// "meals", "weight", both or neither.
        static let keeps = "keeps"
    }

    static func date(from text: String) -> Date? {
        let parts = text.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return Calendar(identifier: .gregorian).date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12))
    }

    static func text(from date: Date) -> String {
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 2000, parts.month ?? 1, parts.day ?? 1)
    }
}
