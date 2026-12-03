import Foundation

/// The Daily Quote card on Me. Original lines, one per day of the year in turn.
enum Quotes {
    static let all = [
        "Small steps every day add up to big changes.",
        "You do not have to be perfect. You only have to keep going.",
        "A habit is a promise you keep to yourself.",
        "Today counts, even if it is small.",
        "Start where you are. Use what you have. Do what you can.",
        "Rest is part of the plan, not the end of it.",
        "Every dot is a vote for the person you want to be.",
        "Missed a day? The streak is a tool, not a judge.",
        "Be gentle with yourself and stubborn with your habits.",
        "The best time to begin is the next five minutes.",
    ]

    static func today(_ date: Date = .now) -> String {
        let day = DayMath.calendar.ordinality(of: .day, in: .year, for: date) ?? 0
        return all[day % all.count]
    }
}
