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
}
