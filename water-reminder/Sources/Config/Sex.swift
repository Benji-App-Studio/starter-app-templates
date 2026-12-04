import Foundation

/// The quiz's first question. Pregnancy and breastfeeding raise the goal.
enum Sex: String, CaseIterable, Identifiable, Sendable {
    case male, female, pregnant, breastfeeding, unspecified
    var id: String { rawValue }
    var title: String {
        switch self {
        case .male: "Male"
        case .female: "Female"
        case .pregnant: "Pregnant"
        case .breastfeeding: "Breastfeeding"
        case .unspecified: "Prefer not to say"
        }
    }
    var symbol: String {
        switch self {
        case .male: "figure.stand"
        case .female: "figure.stand.dress"
        case .pregnant: "figure.and.child.holdinghands"
        case .breastfeeding: "heart.circle"
        case .unspecified: "person.crop.circle"
        }
    }
}
