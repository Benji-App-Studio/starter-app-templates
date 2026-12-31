import Foundation

/// Picks the recommended program.
enum StartFocus: String, AnswerChoice, Codable, Sendable {
    case fullBody, hips, back, sleep, work, posture, exercise

    var title: String {
        switch self {
        case .fullBody: "My whole body"
        case .hips: "My hips"
        case .back: "My back"
        case .sleep: "My sleep"
        case .work: "After work"
        case .posture: "My posture"
        case .exercise: "After exercise"
        }
    }

    /// The pose Noa takes when you choose this.
    var art: String {
        switch self {
        case .fullBody: "noa-triangle"
        case .hips: "noa-butterfly"
        case .back: "noa-cat"
        case .sleep: "noa-supine-twist"
        case .work: "noa-shoulder-cross"
        case .posture: "noa-cobra"
        case .exercise: "noa-quad-stretch"
        }
    }

    /// What she says to it.
    var reply: String {
        switch self {
        case .fullBody: "A bit of everything, then."
        case .hips: "Hips it is. This is a good pose for them."
        case .back: "Your back, then. We keep it gentle."
        case .sleep: "Quiet stretches before bed, then."
        case .work: "Your neck and shoulders will like this."
        case .posture: "Then we open the chest a lot."
        case .exercise: "Good. We look after tired muscles."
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
