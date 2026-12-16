import Foundation

/// The tabs on the New Habit screen.
enum HabitCategory: String, CaseIterable, Identifiable {
    case popular, health, sports, life, time, quit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .popular: "Popular"
        case .health: "Health"
        case .sports: "Sports"
        case .life: "Life"
        case .time: "Time"
        case .quit: "Quit"
        }
    }

    /// The line under the selected category's name.
    var subtitle: String {
        switch self {
        case .popular: "What most people start with"
        case .health: "Small things your body thanks you for"
        case .sports: "Move a little every day"
        case .life: "Habits that make the day feel better"
        case .time: "Make the most of your hours"
        case .quit: "Stay under a limit; under it counts as done"
        }
    }

    /// The SF Symbol in the category's circle.
    var symbol: String {
        switch self {
        case .popular: "flame.fill"
        case .health: "heart.fill"
        case .sports: "figure.run"
        case .life: "house.fill"
        case .time: "clock.fill"
        case .quit: "nosign"
        }
    }
}
