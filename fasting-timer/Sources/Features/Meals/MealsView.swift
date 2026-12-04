import SwiftData
import SwiftUI

/// Meals: today's calories against the target, the four slots with what was eaten, and recipes.
struct MealsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \MealEntry.date) private var meals: [MealEntry]
    @State private var adding: MealSlot?
    @State private var opened: MealEntry?
    @State private var path: [Recipe] = []
    @State private var lockedTaps = 0

    private var today: [MealEntry] {
        let day = FastCalendar.dayNumber(.now)
        return meals.filter { FastCalendar.dayNumber($0.date) == day }
    }
    private var target: Int { BodyMath.dailyTarget(profile: model.profile) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text("Meals")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    CalorieSummaryCard(meals: today, target: target)
                    ForEach(MealSlot.allCases) { slot in
                        MealSlotCard(slot: slot, meals: today.filter { $0.mealSlot == slot }, target: target,
                                     onAdd: { adding = slot }, onOpen: { opened = $0 })
                    }
                    SectionHeader(title: "Recipes")
                    ScrollView(.horizontal) {
                        HStack(spacing: Theme.Spacing.sm) {
                            ForEach(RecipesConfig.recipes) { recipe in
                                let locked = !recipe.isFree && !model.entitled
                                Button { open(recipe, locked: locked) } label: {
                                    RecipeCard(recipe: recipe, isLocked: locked)
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    }
                    .scrollIndicators(.hidden)
                    .padding(.horizontal, -Theme.Spacing.gutter)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .statusBarScrim()
            .sensoryFeedback(.warning, trigger: lockedTaps)
            .navigationDestination(for: Recipe.self) { RecipeDetailView(recipe: $0) }
            .sheet(item: $adding) { AddMealSheet(slot: $0) }
            .sheet(item: $opened) { MealDetailSheet(meal: $0) }
        }
    }

    private func open(_ recipe: Recipe, locked: Bool) {
        if locked {
            lockedTaps += 1
            model.presentPaywall(.plans)
        } else {
            path.append(recipe)
        }
    }
}
