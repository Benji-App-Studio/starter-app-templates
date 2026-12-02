import Foundation

/// How the onboarding answers become the first habits. `focus` picks the starter set,
/// `checkin` picks the reminder time. Edit the names and symbols freely.
enum HabitStarters {
    static let byFocus: [String: [Starter]] = [
        "health": [
            Starter(name: "Drink a glass of water", symbol: "drop.fill"),
            Starter(name: "Walk 20 minutes", symbol: "figure.walk"),
            Starter(name: "Eat a vegetable", symbol: "fork.knife"),
            Starter(name: "In bed by 11", symbol: "bed.double.fill"),
        ],
        "focus": [
            Starter(name: "Plan the day", symbol: "pencil.line"),
            Starter(name: "One hour of deep work", symbol: "laptopcomputer"),
            Starter(name: "No phone for the first hour", symbol: "iphone"),
            Starter(name: "Clear the desk", symbol: "house.fill"),
        ],
        "mind": [
            Starter(name: "Five quiet minutes", symbol: "leaf.fill"),
            Starter(name: "Write three lines", symbol: "pencil.line"),
            Starter(name: "Step outside", symbol: "sun.max.fill"),
            Starter(name: "No screens in bed", symbol: "moon.fill"),
        ],
        "learn": [
            Starter(name: "Read ten pages", symbol: "book.fill"),
            Starter(name: "Practice for 15 minutes", symbol: "music.note"),
            Starter(name: "Learn five new words", symbol: "character.bubble"),
            Starter(name: "Write down one thing learned", symbol: "brain.head.profile"),
        ],
    ]

    static let checkinTimes: [CheckinTime] = [
        CheckinTime(id: "morning", label: "Morning", symbol: "sunrise.fill", time: ClockTime(hour: 7, minute: 30)),
        CheckinTime(id: "midday", label: "Midday", symbol: "sun.max.fill", time: ClockTime(hour: 12, minute: 30)),
        CheckinTime(id: "evening", label: "Evening", symbol: "sunset.fill", time: ClockTime(hour: 18, minute: 30)),
        CheckinTime(id: "night", label: "Night", symbol: "moon.fill", time: ClockTime(hour: 21, minute: 0)),
    ]

    static let defaultFocus = "health"
    static let defaultCheckin = "evening"

    static func starters(focus: String?) -> [Starter] {
        byFocus[focus ?? defaultFocus] ?? byFocus[defaultFocus] ?? []
    }

    static func checkin(_ id: String?) -> CheckinTime {
        checkinTimes.first { $0.id == id } ?? checkinTimes.first { $0.id == defaultCheckin } ?? checkinTimes[0]
    }
}
