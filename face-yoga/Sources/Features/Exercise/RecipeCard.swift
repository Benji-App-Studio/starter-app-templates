import SwiftUI

/// A recipe: the dish, its name and energy.
struct RecipeCard: View {
    let recipe: Recipe
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                ArtImage(name: recipe.art).frame(width: 96, height: 96)
                Text(recipe.title)
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
                // The same row holds the energy or, when locked, the PRO mark, so the cards line up.
                if isLocked {
                    ProBadge()
                } else {
                    Text("\(recipe.kilocalories) kcal")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .padding(.vertical, Theme.Spacing.xxs)
                }
            }
            .padding(Theme.Spacing.sm)
            .frame(width: Theme.Size.recipeCard)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
    }
}
