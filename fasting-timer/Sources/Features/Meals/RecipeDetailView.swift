import SwiftData
import SwiftUI

/// A recipe: picture, numbers, ingredients and steps, and "Log this meal" into its slot.
struct RecipeDetailView: View {
    let recipe: Recipe

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var logged = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Image(recipe.image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.heroArt)
                    .frame(maxWidth: .infinity)
                    .background(Theme.apricotSoft, in: .rect(cornerRadius: Theme.Radius.card))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(recipe.title).font(Theme.Typeface.title).foregroundStyle(Theme.ink)
                    Text("\(recipe.slot.title) · \(recipe.minutes) min · \(recipe.kilocalories) kcal")
                        .font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
                }
                HStack(spacing: Theme.Spacing.xs) {
                    MacroPill(title: "Carbs", grams: recipe.carbs, color: Theme.apricot)
                    MacroPill(title: "Protein", grams: recipe.protein, color: Theme.accent)
                    MacroPill(title: "Fat", grams: recipe.fat, color: Theme.success)
                }
                SectionHeader(title: "Ingredients")
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    ForEach(recipe.ingredients, id: \.self) { item in
                        Label(item, systemImage: "circle.fill")
                            .labelStyle(BulletLabelStyle())
                    }
                }
                .card()
                SectionHeader(title: "Steps")
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Text("\(index + 1)").font(Theme.Typeface.headline).foregroundStyle(Theme.apricot)
                            Text(step).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                        }
                    }
                }
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Log this meal", action: log)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .navigationTitle(recipe.title)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: logged)
    }

    private func log() {
        context.insert(MealEntry(date: .now, slot: recipe.slot, name: recipe.title, kilocalories: recipe.kilocalories,
                                 carbs: recipe.carbs, protein: recipe.protein, fat: recipe.fat))
        try? context.save()
        logged += 1
        dismiss()
    }
}
