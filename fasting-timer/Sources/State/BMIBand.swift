import Foundation

nonisolated enum BMIBand: Sendable {
    case under, normal, over, high

    var title: String {
        switch self {
        case .under: "Below range"
        case .normal: "Normal"
        case .over: "Above range"
        case .high: "High"
        }
    }

    var note: String {
        switch self {
        case .under: "Your plan will focus on steady, regular meals."
        case .normal: "Nice. Your plan will help you keep it that way."
        case .over: "A steady plan can help you move toward your goal."
        case .high: "Small daily habits add up. We'll start gently."
        }
    }
}
