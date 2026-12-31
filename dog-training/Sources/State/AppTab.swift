import Foundation

/// The four tabs: My plan, Explore, Wellbeing and Walks.
enum AppTab: Int, CaseIterable, Identifiable {
    case plan, explore, wellbeing, walks

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .plan: "My plan"
        case .explore: "Explore"
        case .wellbeing: "Wellbeing"
        case .walks: "Walks"
        }
    }

    var symbol: String {
        switch self {
        case .plan: "map"
        case .explore: "book"
        case .wellbeing: "leaf"
        case .walks: "pawprint"
        }
    }
}
