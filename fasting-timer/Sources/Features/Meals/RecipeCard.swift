import SwiftUI

/// A recipe tile in the Meals carousel. Locked tiles show a lock and open the paywall.
struct RecipeCard: View {
    let recipe: Recipe
    let isLocked: Bool
    @ScaledMetric(relativeTo: .headline) private var width = Theme.Size.recipeCard

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ZStack(alignment: .topTrailing) {
                Image(recipe.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.recipeArt, height: Theme.Size.recipeArt)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.apricotSoft, in: .rect(cornerRadius: Theme.Radius.row))
                    .accessibilityHidden(true)
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(Theme.Spacing.xs)
                        .background(Theme.ink.opacity(0.7), in: .circle)
                        .padding(Theme.Spacing.xs)
                        .accessibilityLabel("PRO")
                }
            }
            Text(recipe.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
            Text("\(recipe.minutes) min · \(recipe.kilocalories) kcal")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(width: min(width, Theme.Size.recipeCard * 1.8))
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
