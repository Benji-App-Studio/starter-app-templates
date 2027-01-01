import SwiftData
import SwiftUI

/// The first food, right here at the table: one tap, and Berry bites. The app opens with that bite in it.
struct FirstBitePage: View {
    let today: Int
    let hasEaten: Bool
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context

    private static let common = ["coffee", "banana", "toast", "egg", "latte", "oatmeal", "apple", "greek-yogurt", "sandwich", "pasta"]

    private var foods: [Food] {
        Array(Self.common.compactMap(FoodCatalog.food(id:)).filter { $0.tags.isDisjoint(with: model.answers.avoids) }.prefix(6))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                QuizTitle(title: hasEaten ? "That was your first bite" : "What did you eat today?",
                          detail: hasEaten ? "The size of the bite is the size of the food. That is all there is to it." : "Tap one and watch the donut.")
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(foods) { food in
                        Button { eat(food) } label: {
                            HStack(spacing: Theme.Spacing.xs) {
                                MiniDonut(eaten: Double(food.calories) / Double(model.dailyTarget), size: 28)
                                Text(food.shortName).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                            }
                            .padding(.leading, Theme.Spacing.xs)
                            .padding(.trailing, Theme.Spacing.md)
                            .frame(minHeight: 48)
                            .background(Theme.card, in: .capsule)
                            .contentShape(.capsule)
                        }
                        .buttonStyle(.press)
                        .accessibilityLabel("\(food.name), \(food.calories) calories")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footBar {
            Button(hasEaten ? "Open my day" : "Nothing yet") { model.funnel = .app }
                .buttonStyle(.primary)
            Button("It was something else") {
                model.pendingMeal = Meal.forTime(.now)
                model.funnel = .app
            }
            .font(Theme.Typeface.calloutStrong)
            .foregroundStyle(Theme.ink)
            .frame(minHeight: Theme.Size.target)
        }
        .sensoryFeedback(.impact, trigger: hasEaten)
    }

    private func eat(_ food: Food) {
        context.insert(FoodLog(day: today, meal: Meal.forTime(.now), food: food, servings: 1))
        try? context.save()
    }
}

extension Food {
    /// The name up to the first comma: "Coffee" for "Coffee, black".
    var shortName: String { String(name.prefix { $0 != "," }) }
}
