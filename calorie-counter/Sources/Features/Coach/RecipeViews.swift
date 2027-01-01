import SwiftData
import SwiftUI

/// A recipe in the list: its plate, its name, minutes and calories.
struct RecipeRow: View {
    let recipe: Recipe
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                Art(recipe.image, height: 74).frame(width: 84, height: 74)
                VStack(alignment: .leading, spacing: 2) {
                    Text(recipe.name).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                    Text("\(recipe.minutes) min, \(recipe.food.calories.formatted()) kcal").font(Theme.Typeface.callout).foregroundStyle(Theme.body)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: isLocked ? "lock.fill" : "chevron.right")
                    .font(.system(.footnote, design: .rounded).weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
            .card(padding: Theme.Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(.press)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(isLocked ? "Premium" : "")
    }
}

/// How to make it, and one tap to log it.
struct RecipeSheet: View {
    let recipe: Recipe
    let today: Int
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var meal = Meal.forTime(.now)

    var body: some View {
        let food = recipe.food
        SheetPage(title: recipe.name) {
            Art(recipe.image, height: 190)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.lg)
                .background { TableCloth(scalloped: false) }
                .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                fact("\(food.calories)", "kcal")
                fact("\(Int(food.carbs.rounded())) g", "carbs")
                fact("\(Int(food.protein.rounded())) g", "protein")
                fact("\(Int(food.fat.rounded())) g", "fat")
            }
            .card(padding: Theme.Spacing.sm)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                SectionTitle(text: "For one plate")
                ForEach(recipe.parts, id: \.self) { part in
                    Text(part.text).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                }
            }
            .card()
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                SectionTitle(text: "\(recipe.minutes) minutes")
                ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Text("\(index + 1)")
                            .font(Theme.Typeface.calloutStrong)
                            .foregroundStyle(Theme.accentInk)
                            .frame(width: 20, alignment: .leading)
                        Text(step).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .card()
        } foot: {
            Picker("Meal", selection: $meal) { ForEach(Meal.allCases) { Text($0.label).tag($0) } }
                .pickerStyle(.segmented)
                .padding(.bottom, Theme.Spacing.xs)
            Button("I ate this") {
                context.insert(FoodLog(day: today, meal: meal, food: food, servings: 1))
                try? context.save()
                dismiss()
            }
            .buttonStyle(.primary)
        }
    }

    private func fact(_ value: String, _ name: String) -> some View {
        VStack(spacing: 0) {
            Text(value).font(Theme.Typeface.strong.monospacedDigit()).foregroundStyle(Theme.ink)
            Text(name).font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
