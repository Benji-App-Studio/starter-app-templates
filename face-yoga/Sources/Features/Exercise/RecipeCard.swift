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
                Text("\(recipe.kilocalories) kcal")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.sm)
            .frame(width: Theme.Size.recipeCard)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay(alignment: .topTrailing) {
                if isLocked { ProBadge().padding(Theme.Spacing.xs) }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
    }
}
