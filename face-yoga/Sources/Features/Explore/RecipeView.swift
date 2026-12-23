import SwiftUI

/// A recipe: the dish, its energy and tags, three nutrition rings, ingredients and the method.
struct RecipeView: View {
    let recipe: Recipe

    @Environment(AppModel.self) private var model
    private var isLiked: Bool { model.likes.contains(recipe.id) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.sm) {
                    ArtImage(name: recipe.art)
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                    Text(recipe.title)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Label("Total kcal: \(recipe.kilocalories)", systemImage: "flame.fill")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.accent)
                }
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity)
                .background(Tint.butter.color, in: .rect(cornerRadius: Theme.Radius.card))

                FlowTags(tags: recipe.tags)

                block("Nutrition") {
                    HStack(alignment: .top) {
                        NutritionRing(title: "Carbs", percent: recipe.carbs, color: Theme.sage)
                        NutritionRing(title: "Protein", percent: recipe.protein, color: Theme.gold)
                        NutritionRing(title: "Fat", percent: recipe.fat, color: Theme.accent)
                    }
                    .frame(maxWidth: .infinity)
                }
                block("Ingredients") {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(recipe.ingredients, id: \.self) { item in
                            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                                Circle().fill(Theme.accent).frame(width: 6, height: 6)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                                    Text(item.amount).font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
                                }
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                block("Instructions") {
                    Text(recipe.instructions)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(isLiked ? "Unlike" : "Like", systemImage: isLiked ? "heart.fill" : "heart") {
                    model.toggleLike(recipe.id)
                }
                .tint(isLiked ? Theme.accent : Theme.ink)
                .contentTransition(.symbolEffect(.replace))
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: isLiked)
    }

    private func block<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title).font(Theme.Typeface.title3).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            content()
        }
    }
}
