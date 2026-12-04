import SwiftUI

/// The first item in the carousel: the active character's face. Opens the collection.
struct CritterAvatarButton: View {
    let critter: Critter
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(critter.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.carouselCup)
                Text(critter.name.uppercased())
                    .font(Theme.Typeface.tinyLabel)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(Theme.Scale.hero)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .padding(.top, Theme.Spacing.xs)
            }
            .frame(width: Theme.Size.carouselItem)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Characters, \(critter.name) active")
    }
}
