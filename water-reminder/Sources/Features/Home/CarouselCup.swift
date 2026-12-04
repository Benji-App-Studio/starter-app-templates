import SwiftUI

/// One drink in Home's carousel: its cup with a small + and its name in capitals.
struct CarouselCup: View {
    let beverage: Beverage
    let locked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                CupIcon(style: beverage.cup, color: beverage.hex)
                    .frame(height: Theme.Size.carouselCup)
                    .overlay(alignment: .bottom) {
                        Image(systemName: locked ? "lock.fill" : "plus")
                            .font(.system(size: 8, weight: .heavy))
                            .foregroundStyle(.white)
                            .frame(width: Theme.Size.plusBadge, height: Theme.Size.plusBadge)
                            .background(locked ? Theme.secondary : Theme.mint, in: .circle)
                            .overlay(Circle().strokeBorder(Theme.background, lineWidth: 2))
                            .offset(y: 6)
                    }
                Text(beverage.name.uppercased())
                    .font(Theme.Typeface.tinyLabel)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.hero)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .padding(.top, Theme.Spacing.xs)
            }
            .frame(width: Theme.Size.carouselItem)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Add \(beverage.name)")
        .accessibilityValue(locked ? "Pro" : "")
    }
}
