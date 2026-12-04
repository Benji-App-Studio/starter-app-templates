import SwiftUI

/// Pro tour page four: a phone with the user's daily calories and how they split into protein,
/// carbs and fat, from the onboarding answers.
struct ProMealArt: View {
    let calories: Int
    let protein: Int
    let carbs: Int
    let fat: Int

    var body: some View {
        ProPhoneFrame {
            VStack(spacing: 0) {
                Text(calories, format: .number)
                    .font(Theme.Typeface.numeralMedium)
                    .foregroundStyle(Theme.ink)
                Text("kcal a day")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            macro("Protein", grams: protein, kcalPerGram: 4, tint: Theme.protein)
            macro("Carbs", grams: carbs, kcalPerGram: 4, tint: Theme.carbs)
            macro("Fat", grams: fat, kcalPerGram: 9, tint: Theme.fat)
        }
        .accessibilityElement(children: .combine)
    }

    private func macro(_ name: String, grams: Int, kcalPerGram: Int, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack {
                Text(name)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(grams) g")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.muted)
            }
            FillBar(value: calories > 0 ? Double(grams * kcalPerGram) / Double(calories) : 0, tint: tint)
        }
    }
}
