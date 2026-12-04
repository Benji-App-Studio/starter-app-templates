import Foundation

/// The daily affirmation shown by "I get motivated". One a day, in order.
enum Affirmations {
    static let all = [
        "Every craving I let pass makes the next one weaker.",
        "I'm not giving something up. I'm getting my time back.",
        "I can do hard things, one moment at a time.",
        "My breath is mine again.",
        "Today I choose the version of me I'm proud of.",
        "A slip doesn't erase my progress.",
        "I am stronger than an old habit.",
        "Each day free is a gift I give myself.",
        "I don't need a cigarette to take a break.",
        "My reasons are bigger than this moment.",
        "Calm is something I can return to.",
        "I'm learning a new way to live, and it suits me.",
        "Small steps still move me forward.",
        "I trust myself more every day.",
    ]

    static func today(_ date: Date = .now, calendar: Calendar = .current) -> String {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        return all[day % all.count]
    }
}
