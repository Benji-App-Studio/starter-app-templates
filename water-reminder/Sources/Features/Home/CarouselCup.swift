import SwiftUI

/// One drink in Home's carousel: its cup with a small + in a lighter shade of the drink, and its
/// name in quiet capitals.
struct CarouselCup: View {
    let beverage: Beverage
    let locked: Bool
    let action: () -> Void

    /// A lighter shade of the drink, so the + reads as part of the cup.
    private var badgeTint: Color { Color(light: beverage.hex, dark: beverage.hex).mix(with: .white, by: 0.3) }

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                CupIcon(style: beverage.cup, color: beverage.hex)
                    .frame(height: Theme.Size.carouselCup)
                    .overlay(alignment: .bottom) {
                        Image(systemName: locked ? "lock.fill" : "plus")
                            .font(.system(size: 9, weight: .black))
                            .foregroundStyle(.white)
                            .frame(width: Theme.Size.plusBadge, height: Theme.Size.plusBadge)
                            .background(locked ? Theme.quiet : badgeTint, in: .circle)
                            .offset(y: 5)
                    }
                Text(beverage.name.uppercased())
                    .font(Theme.Typeface.tinyLabel)
                    .tracking(0.8)
                    .foregroundStyle(Theme.quiet)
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
