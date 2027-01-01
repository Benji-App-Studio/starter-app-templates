import Foundation

/// What the person wants. Sets the calories and the words of the later questions.
enum Goal: String, CaseIterable {
    case lose
    case recomp
    case muscle
    case healthy

    var label: String {
        switch self {
        case .lose: "Lose weight"
        case .recomp: "Lose fat and gain muscle"
        case .muscle: "Gain muscle"
        case .healthy: "Eat well and keep my weight"
        }
    }

    var asksTargetWeight: Bool { self != .healthy }
}
