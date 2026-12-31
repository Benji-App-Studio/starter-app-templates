import SwiftUI

/// A big answer card (Yes / No, Male / Female): art over an uppercase label.
struct SquareChoiceCard<Art: View>: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    @ViewBuilder let art: Art

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.md) {
                art
                    .accessibilityHidden(true)
                Text(title.uppercased())
                    .font(Theme.Typeface.button)
                    .foregroundStyle(isSelected ? Theme.select : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.button)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.squareCard)
            .tileBackground(isSelected: isSelected, radius: Theme.Radius.hero)
            .contentShape(.rect(cornerRadius: Theme.Radius.hero))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(CardPressStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
