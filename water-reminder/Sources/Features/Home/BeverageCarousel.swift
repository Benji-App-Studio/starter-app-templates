import SwiftUI

/// The row under the character: the active character, then every drink shown on Home.
struct BeverageCarousel: View {
    let critter: Critter
    let beverages: [Beverage]
    let isPro: Bool
    let onCritter: () -> Void
    let onBeverage: (Beverage) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                CritterAvatarButton(critter: critter, action: onCritter)
                ForEach(beverages) { beverage in
                    CarouselCup(beverage: beverage, locked: !isPro && !beverage.free) {
                        onBeverage(beverage)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
        }
        .scrollIndicators(.hidden)
    }
}
