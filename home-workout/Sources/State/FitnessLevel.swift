import Foundation

/// The onboarding fitness level. It sets the work and rest lengths and the default number of rounds.
enum FitnessLevel: Int, CaseIterable, Identifiable {
    case beginner, intermediate, advanced

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .beginner: "Beginner"
        case .intermediate: "Intermediate"
        case .advanced: "Advanced"
        }
    }

    var points: [String] {
        switch self {
        case .beginner: [
            "New to working out, or back after a long break.",
            "Longer rests between moves while you learn the form.",
        ]
        case .intermediate: [
            "Worked out regularly over the last six months.",
            "Comfortable with push-ups, squats and lunges.",
        ]
        case .advanced: [
            "Train hard several times a week.",
            "Longer work intervals and two rounds by default.",
        ]
        }
    }

    /// The pose the partner shows on the level step.
    var pose: String {
        switch self {
        case .beginner: "march"
        case .intermediate: "squat"
        case .advanced: "jumping-jacks"
        }
    }

    var workSeconds: Int {
        switch self {
        case .beginner, .intermediate: 30
        case .advanced: 40
        }
    }

    var restSeconds: Int {
        switch self {
        case .beginner: 15
        case .intermediate, .advanced: 10
        }
    }

    var defaultRounds: Int {
        self == .advanced ? 2 : 1
    }
}
