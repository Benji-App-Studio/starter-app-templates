import Foundation

/// Onboarding step 8. Active people see recovery classes on Home.
enum ExerciseFrequency: String, ChatChoice, Codable, Sendable {
    case rarely, walk, oneTwo, threeFour, fiveSeven

    var title: String {
        switch self {
        case .rarely: "Rarely"
        case .walk: "I just walk"
        case .oneTwo: "1-2 times a week"
        case .threeFour: "3-4 times a week"
        case .fiveSeven: "5-7 times a week"
        }
    }
}

extension ExerciseFrequency {
    /// Three or more workouts a week brings recovery classes to Home.
    var isActive: Bool { self == .threeFour || self == .fiveSeven }
}
