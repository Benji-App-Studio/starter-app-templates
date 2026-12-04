import Foundation

/// One affirmation a day, picked by the day of the year.
enum AffirmationConfig {
    static let all = [
        "You are allowed to be exactly who you are.",
        "Small steps still move you forward.",
        "Your feelings are information, not instructions.",
        "Rest is part of the work.",
        "You can begin again at any moment of the day.",
        "Being kind to yourself is a skill you are practising.",
        "You do not have to earn a slow morning.",
        "Today you only have to do today.",
        "Growth can be quiet and still be real.",
        "You are more than your most anxious thought.",
        "It is okay to outgrow what once fit.",
        "Your pace is a fine pace.",
        "Noticing how you feel is already a kind of care.",
        "You have handled hard days before.",
    ]

    static func today(_ date: Date = .now) -> String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return all[day % all.count]
    }
}
