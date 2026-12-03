import Foundation

/// What brings the person here (quiz step 6). Drives the wording of later steps, the calorie
/// adjustment and the prediction headline.
enum Goal: String, CaseIterable {
    case lose
    case recomp
    case muscle
    case healthy

    var label: String {
        switch self {
        case .lose: "Losing weight"
        case .recomp: "Gaining muscle and losing fat"
        case .muscle: "Gaining muscle, losing fat is secondary"
        case .healthy: "Eating healthier without losing weight"
        }
    }

    /// Profile header label.
    var shortLabel: String {
        switch self {
        case .lose: "Lose weight"
        case .recomp: "Tone up"
        case .muscle: "Build muscle"
        case .healthy: "Eat healthier"
        }
    }

    /// The serif lead-in above the target weight question.
    var targetLead: String {
        switch self {
        case .lose: "So you are here to lose weight!"
        case .recomp: "So you want to tone up!"
        case .muscle: "So you want to build muscle!"
        case .healthy: "So you want to eat healthier!"
        }
    }

    var asksTargetWeight: Bool { self != .healthy }
}
