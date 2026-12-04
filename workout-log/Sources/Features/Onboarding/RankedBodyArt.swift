import SwiftUI

/// Tour page two: the front body map coloured by rank, with three callouts.
struct RankedBodyArt: View {
    var body: some View {
        BodyMap(height: Theme.Size.tourArt, showsBack: false) { muscle in
            switch muscle {
            case .chest, .legs: Theme.accent
            case .core: Theme.select
            case .arms, .shoulders: Theme.gold
            case .back: Theme.bodyBase
            }
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .topLeading) {
            RankCallout(muscle: MuscleGroup.chest.rawValue, tier: .elite, tint: Theme.accent)
                .padding(.top, Theme.Size.heroInset)
        }
        .overlay(alignment: .trailing) {
            RankCallout(muscle: MuscleGroup.core.rawValue, tier: .diamond, tint: Theme.select)
        }
        .overlay(alignment: .bottomLeading) {
            RankCallout(muscle: MuscleGroup.legs.rawValue, tier: .elite, tint: Theme.accent)
                .padding(.bottom, Theme.Size.heroInset)
        }
    }
}
