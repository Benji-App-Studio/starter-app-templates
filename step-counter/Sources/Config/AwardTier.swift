import SwiftUI

enum AwardTier {
    case bronze, silver, gold, mint

    var color: Color {
        switch self {
        case .bronze: Theme.Tier.bronze
        case .silver: Theme.Tier.silver
        case .gold: Theme.Tier.gold
        case .mint: Theme.Tier.mint
        }
    }
}
