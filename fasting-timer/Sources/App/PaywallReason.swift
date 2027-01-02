import Foundation

/// What the person wanted when the plans opened. The page names it.
enum PaywallReason: String {
    case general, longCandle, recipes, weight

    var title: String {
        switch self {
        case .general: "More with Pro"
        case .longCandle: "Longer candles"
        case .recipes: "All the recipes"
        case .weight: "Your whole weight history"
        }
    }

    func text(care: Bool) -> String {
        switch self {
        case .general: care ? "Your candle is free and stays free."
            : "Candles up to 18 hours are free and stay free."
        case .longCandle: "For people who have fasted for a long time. Candles up to 18 hours stay free."
        case .recipes: "Two recipes are free. With Pro you can open all of them."
        case .weight: "The last week is free. With Pro you see every month since you began."
        }
    }
}
