import Foundation

/// The rotating tip on the dashboard's statistics card.
enum Tips {
    static let all = [
        "A slip is a chance to learn what you need. Log it and carry on.",
        "Cravings usually fade within a few minutes. Breathe through one.",
        "Drink a glass of water when the urge shows up.",
        "Change one small thing about your coffee routine this week.",
        "Tell someone you trust that you're quitting.",
        "Your compass sentence is there for the hard moments. Read it today.",
        "Plan your first ten minutes tomorrow morning.",
        "Look at what a year of savings adds up to on the Money card.",
    ]

    static func today(_ date: Date = .now, calendar: Calendar = .current) -> String {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        return all[day % all.count]
    }
}
