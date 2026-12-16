import SwiftUI

extension RankTier {
    /// The colour a tier paints on the bodygraph and progress bars, quiet to loud.
    var ranksTint: Color {
        switch self {
        case .stone: Theme.stone
        case .bronze: Theme.bronze
        case .silver: Theme.muted
        case .gold: Theme.gold
        case .platinum: Theme.select
        case .diamond: Theme.carbs
        case .elite: Theme.accent
        case .legend: Theme.record
        }
    }
}
