import SwiftData
import SwiftUI

/// One recipe. A step is ticked while you cook.
struct RecipeView: View {
    let recipe: Recipe
    @Environment(Navigator.self) private var navigator
    @State private var done: Set<Int> = []

    var body: some View {
        SheetPage(title: recipe.title, note: "\(recipe.minutes) minutes, \(recipe.kilocalories) kcal") {
            Image(recipe.image).resizable().scaledToFit().frame(maxWidth: .infinity).frame(height: 190).accessibilityHidden(true)
            FactRow(facts: [("\(Int(recipe.carbs)) g", "carbs"), ("\(Int(recipe.protein)) g", "protein"), ("\(Int(recipe.fat)) g", "fat")])
            Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.xs) {
                CardTitle("You need")
                ForEach(recipe.ingredients, id: \.self) { Text($0).font(Theme.Typeface.body).foregroundStyle(Theme.ink) }
            }
            RowCard(title: "How") {
                ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                    if index > 0 { RowLine(inset: 40) }
                    let isDone = done.contains(index)
                    Button { if done.remove(index) == nil { done.insert(index) } } label: {
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Image(systemName: isDone ? "checkmark.circle.fill" : "circle").font(.title3).foregroundStyle(isDone ? Theme.honeyInk : Theme.secondary).frame(width: 28)
                            Text(step).font(Theme.Typeface.body).foregroundStyle(isDone ? Theme.secondary : Theme.ink).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.vertical, Theme.Spacing.sm)
                        .contentShape(.rect)
                    }
                    .buttonStyle(SinkStyle())
                    .accessibilityAddTraits(isDone ? .isSelected : [])
                }
            }
            .animation(Motion.quick, value: done)
            .sensoryFeedback(.selection, trigger: done)
        } foot: {
            MainButton(title: "I ate this", action: eat)
        }
    }

    /// Opens the form with the recipe in it, so the time and the candle are asked there.
    private func eat() {
        var draft = MealDraft()
        draft.name = recipe.title
        draft.slot = recipe.slot
        draft.kilocalories = "\(recipe.kilocalories)"
        draft.carbs = "\(Int(recipe.carbs))"
        draft.protein = "\(Int(recipe.protein))"
        draft.fat = "\(Int(recipe.fat))"
        navigator.sheet = .ate(draft)
    }
}
