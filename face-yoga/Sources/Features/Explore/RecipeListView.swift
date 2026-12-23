import SwiftUI

/// Every recipe. Locked ones open the plans.
struct RecipeListView: View {
    @Environment(AppModel.self) private var model
    @State private var lockedTaps = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(RecipesConfig.all) { recipe in
                    let locked = recipe.isPro && !model.entitled
                    if locked {
                        Button {
                            lockedTaps += 1
                            model.presentPaywall()
                        } label: { row(recipe, locked: true) }
                            .buttonStyle(PressStyle())
                    } else {
                        NavigationLink(value: recipe) { row(recipe, locked: false) }
                            .buttonStyle(PressStyle())
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Recipes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(.warning, trigger: lockedTaps)
    }

    private func row(_ recipe: Recipe, locked: Bool) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtImage(name: recipe.art).frame(width: Theme.Size.thumb + Theme.Spacing.xs, height: Theme.Size.thumb + Theme.Spacing.xs)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(recipe.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Text("\(recipe.kilocalories) kcal")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if locked { ProBadge() }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }
}
