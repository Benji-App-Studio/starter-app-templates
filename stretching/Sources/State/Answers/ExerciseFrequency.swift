import Foundation

/// Active people see recovery classes on Home.
enum ExerciseFrequency: String, AnswerChoice, Codable, Sendable {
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

    /// The pose Noa takes when you choose this.
    var art: String {
        switch self {
        case .rarely: "noa-cat"
        case .walk: "noa-standing-fold"
        case .oneTwo: "noa-low-lunge"
        case .threeFour: "noa-quad-stretch"
        case .fiveSeven: "noa-down-dog"
        }
    }

    /// What she says to it.
    var reply: String {
        switch self {
        case .rarely: "No problem. This is an easy way in."
        case .walk: "Walking is good. We add the stretch."
        case .oneTwo: "A nice balance."
        case .threeFour: "I will add classes for recovery."
        case .fiveSeven: "A lot. I will add classes for recovery."
        }
    }
}

extension ExerciseFrequency {
    /// Three or more workouts a week brings recovery classes to Home.
    var isActive: Bool { self == .threeFour || self == .fiveSeven }
}
