import SwiftUI

/// The first item in the carousel: the active character in a soft circle with a swap badge. Opens
/// the collection.
struct CritterAvatarButton: View {
    let critter: Critter
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(decorative: critter.imageName)
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Spacing.xxs)
                    .frame(width: Theme.Size.carouselCup + Theme.Spacing.xxs, height: Theme.Size.carouselCup + Theme.Spacing.xxs)
                    .background(Theme.surface, in: .circle)
                    .overlay(alignment: .bottom) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 8, weight: .black))
                            .foregroundStyle(.white)
                            .frame(width: Theme.Size.plusBadge, height: Theme.Size.plusBadge)
                            .background(Theme.quiet, in: .circle)
                            .offset(y: 5)
                    }
                Text(critter.name.uppercased())
                    .font(Theme.Typeface.tinyLabel)
                    .tracking(0.8)
                    .foregroundStyle(Theme.quiet)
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
