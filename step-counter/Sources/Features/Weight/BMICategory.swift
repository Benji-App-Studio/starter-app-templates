import SwiftUI

enum BMICategory {
    case under, healthy, over, obese

    init(bmi: Double) {
        switch bmi {
        case ..<18.5: self = .under
        case ..<25: self = .healthy
        case ..<30: self = .over
        default: self = .obese
        }
    }

    var title: String {
        switch self {
        case .under: "Underweight"
        case .healthy: "Healthy"
        case .over: "Overweight"
        case .obese: "Obese"
        }
    }

    var color: Color {
        switch self {
        case .under: Theme.Metric.distance
        case .healthy: Theme.mint
        case .over: Theme.Tier.gold
        case .obese: Theme.Metric.calories
        }
    }
}
