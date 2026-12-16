import SwiftUI

/// The active character as an empty silhouette that fills from the bottom with the day's drinks,
/// one colour per beverage. When the goal is met it turns into the full-colour character.
struct CritterFill: View {
    let critter: Critter
    let bands: [IntakeBand]
    let goalMl: Int
    let isComplete: Bool
    var ripples = true

    var body: some View {
        Image(decorative: critter.imageName)
            .resizable()
            .renderingMode(.template)
            .scaledToFit()
            .foregroundStyle(Theme.silhouette)
            .overlay {
                BandStack(bands: bands, goalMl: goalMl, ripples: ripples && !isComplete)
                    .mask {
                        Image(decorative: critter.imageName).resizable().scaledToFit()
                    }
                    .animation(Motion.fill, value: bands)
            }
            .overlay {
                Image(decorative: critter.imageName)
                    .resizable()
                    .scaledToFit()
                    .opacity(isComplete ? 1 : 0)
                    .animation(Motion.fill, value: isComplete)
            }
            .accessibilityElement()
            .accessibilityLabel(critter.name)
    }
}
