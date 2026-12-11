import Foundation

/// Onboarding step 10, several allowed. Each one adds a class row on Home.
enum FitnessPreference: String, ChatChoice, Codable, Sendable {
    case gym, yoga, dance, running, weights, martialArts, gymnastics, skating, crossTraining, other

    var title: String {
        switch self {
        case .gym: "Gym"
        case .yoga: "Yoga"
        case .dance: "Dance / Aerial"
        case .running: "Running"
        case .weights: "Weight lifting"
        case .martialArts: "Martial arts"
        case .gymnastics: "Gymnastics / Cheer"
        case .skating: "Figure skating"
        case .crossTraining: "Cross training"
        case .other: "Other"
        }
    }
}

extension FitnessPreference {
    /// The body area this sport leans on, for its class row on Home.
    var area: BodyArea {
        switch self {
        case .gym, .weights, .crossTraining: .shoulders
        case .yoga, .other: .fullBody
        case .dance, .gymnastics, .skating: .hamstrings
        case .running: .legs
        case .martialArts: .hips
        }
    }

    /// How the Home row names it, e.g. "For your running".
    var rowTitle: String {
        switch self {
        case .other: "For your training"
        case .dance: "For dance and aerial"
        case .gymnastics: "For gymnastics and cheer"
        default: "For your \(title.lowercased())"
        }
    }
}
