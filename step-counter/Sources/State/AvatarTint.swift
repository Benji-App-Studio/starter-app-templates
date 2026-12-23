import SwiftUI

/// The colors a profile avatar can take. Index-stable: the profile stores the raw value.
enum AvatarTint: Int, CaseIterable, Identifiable {
    case sunrise, mint, sky, violet, rose, gold, slate

    var id: Int { rawValue }

    var color: Color {
        switch self {
        case .sunrise: Theme.accent
        case .mint: Theme.mint
        case .sky: Theme.Metric.distance
        case .violet: Theme.Metric.floors
        case .rose: Theme.Metric.calories
        case .gold: Theme.Tier.gold
        case .slate: Theme.Tier.silver
        }
    }

    var name: String {
        switch self {
        case .sunrise: "Sunrise"
        case .mint: "Mint"
        case .sky: "Sky"
        case .violet: "Violet"
        case .rose: "Rose"
        case .gold: "Gold"
        case .slate: "Slate"
        }
    }
}
