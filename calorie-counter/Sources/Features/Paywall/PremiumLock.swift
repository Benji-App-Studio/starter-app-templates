import Foundation

/// What the person wanted to open. The price page names it, so it answers the tap.
enum PremiumLock: String, Identifiable {
    case general, lesson, recipe, week, nutrients, longFast

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: PaywallConfig.title
        case .lesson: "This lesson is Premium"
        case .recipe: "This recipe is Premium"
        case .week: "Your week is Premium"
        case .nutrients: "Fibre, sugars and salt are Premium"
        case .longFast: "Fasts over 16 hours are Premium"
        }
    }
}
