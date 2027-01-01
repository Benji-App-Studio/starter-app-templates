import Foundation

/// Who drinks. Pregnancy and breastfeeding raise the goal.
enum Sex: String, CaseIterable, Identifiable, Sendable {
    case female, male, pregnant, breastfeeding, unspecified
    var id: String { rawValue }
    var title: String {
        switch self {
        case .female: "Woman"
        case .male: "Man"
        case .pregnant: "Pregnant"
        case .breastfeeding: "Breastfeeding"
        case .unspecified: "I would rather not say"
        }
    }
}
