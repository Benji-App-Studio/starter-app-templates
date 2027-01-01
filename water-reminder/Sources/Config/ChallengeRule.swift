import Foundation

/// What a challenge forbids or asks for on each of its days, on top of meeting the goal.
enum ChallengeRule: Sendable {
    case noSugar
    case noCaffeine
    case noAlcohol
    /// The first drink of the day before this hour.
    case earlyStart(beforeHour: Int)

    /// True when the day's drinks keep the rule.
    func isKept(by drinks: [Drink]) -> Bool {
        switch self {
        case .noSugar: !drinks.contains { $0.sugary }
        case .noCaffeine: !drinks.contains { $0.caffeineMg > 5 }
        case .noAlcohol: !drinks.contains { $0.alcohol }
        case .earlyStart(let hour):
            drinks.contains { Calendar.current.component(.hour, from: $0.loggedAt) < hour }
        }
    }

    /// The rule in one line, for the challenge page and the day check.
    var summary: String {
        switch self {
        case .noSugar: "A full glass each day, with no juice, soda, lemonade or other sugary drinks."
        case .noCaffeine: "A full glass each day, with no coffee, black tea, latte, soda or energy drinks."
        case .noAlcohol: "A full glass each day, with no beer, wine or other alcohol."
        case .earlyStart(let hour): "A full glass each day, with the first drink before \(ReminderSchedule.hourText(hour))."
        }
    }
}
