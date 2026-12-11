import Foundation

/// Onboarding step 4. Picks the recommended program.
enum StartFocus: String, ChatChoice, Codable, Sendable {
    case fullBody, hips, back, sleep, work, posture, exercise

    var title: String {
        switch self {
        case .fullBody: "Improve full body health"
        case .hips: "Improve hip mobility"
        case .back: "Relieve back pain"
        case .sleep: "Improve sleep patterns"
        case .work: "Recover from work"
        case .posture: "Improve posture"
        case .exercise: "Recover from exercise"
        }
    }
}

extension StartFocus {
    /// The program recommended after onboarding.
    var programID: String {
        switch self {
        case .fullBody: "full-body-health"
        case .hips: "hip-mobility"
        case .back: "back-relief"
        case .sleep: "better-sleep"
        case .work: "desk-recovery"
        case .posture: "posture"
        case .exercise: "exercise-recovery"
        }
    }
}
