import Foundation

/// The groups on the New Habit page.
enum HabitCategory: String, CaseIterable, Identifiable {
    case starters, health, sports, life, time, quit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .starters: "First ones"
        case .health: "Health"
        case .sports: "Sports"
        case .life: "Life"
        case .time: "Time"
        case .quit: "Quit"
        }
    }

    /// The line under the chosen group's name.
    var subtitle: String {
        switch self {
        case .starters: "Easy to start, easy to count"
        case .health: "Food, sleep and care"
        case .sports: "Move a little every day"
        case .life: "Home, money and people"
        case .time: "Learning and making"
        case .quit: "Stay at or under a number, and the day prints itself"
        }
    }
}
