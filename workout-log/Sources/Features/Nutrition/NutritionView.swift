import SwiftData
import SwiftUI

/// The day's food: the header, a day switcher, calories left in a ring (goal minus food), protein,
/// carbs and fat against their targets, ADD MEAL, then Breakfast, Lunch, Dinner and Snack. Meals
/// are typed in by hand; tap one to edit it, swipe it to delete.
struct NutritionView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \Meal.date) private var meals: [Meal]
    @State private var day = DateMath.startOfDay(.now)
    @State private var editor: MealEditorRoute?
    @State private var pendingDelete: Meal?
    @State private var confirmsDelete = false
    @State private var showsReminders = false
    @State private var saves = 0

    var body: some View {
        let profile = model.profile
        let dayMeals = meals.filter { DateMath.calendar.isDate($0.date, inSameDayAs: day) }
        let targets = NutritionMath.macros(profile)
        List {
            Section {
                VStack(spacing: Theme.Spacing.xl) {
                    DaySwitcher(day: $day)
                    CalorieSummary(goal: NutritionMath.dailyCalories(profile), food: dayMeals.reduce(0) { $0 + $1.kcal })
                    HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        NutritionMacroRing(title: "Protein", symbol: "fish.fill", grams: dayMeals.reduce(0) { $0 + $1.proteinG },
                                  target: targets.protein, tint: Theme.protein)
                        NutritionMacroRing(title: "Carbs", symbol: "leaf.fill", grams: dayMeals.reduce(0) { $0 + $1.carbsG },
                                  target: targets.carbs, tint: Theme.carbs)
                        NutritionMacroRing(title: "Fat", symbol: "drop.fill", grams: dayMeals.reduce(0) { $0 + $1.fatG },
                                  target: targets.fat, tint: Theme.fat)
                    }
                    PrimaryButton(title: "Add meal", systemImage: "plus") {
                        editor = .new(MealSlot.forHour(DateMath.calendar.component(.hour, from: .now)))
                    }
                }
                .padding(Theme.Spacing.md)
                .cardBackground(radius: Theme.Radius.hero)
                .plainListRow()
            }
            ForEach(MealSlot.allCases) { slot in
                let slotMeals = dayMeals.filter { $0.mealSlot == slot }
                Section {
                    if slotMeals.isEmpty {
                        AddRow(title: "Add \(slot.title.lowercased())", detail: emptyLine(for: slot)) {
                            editor = .new(slot)
                        }
                        .plainListRow()
                    } else {
                        ForEach(slotMeals) { meal in
                            Button { editor = .edit(meal) } label: { MealRow(meal: meal) }
                                .buttonStyle(CardPressStyle())
                                .accessibilityHint("Opens the meal to edit")
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button { pendingDelete = meal; confirmsDelete = true } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    .tint(Theme.danger)
                                }
                                .plainListRow()
                        }
                    }
                } header: {
                    MealSectionHeader(slot: slot, kcal: slotMeals.reduce(0) { $0 + $1.kcal }) { editor = .new(slot) }
                        .plainListRow()
                }
            }
        }
        .listStyle(.plain)
        .listSectionSpacing(Theme.Spacing.xs)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .animation(Motion.step, value: dayMeals.map(\.persistentModelID))
        .safeAreaInset(edge: .top, spacing: 0) {
            AppHeader { showsReminders = true }
                .background(Theme.background)
        }
        .sheet(item: $editor) { route in
            MealForm(route: route, day: day) { saves += 1 }
        }
        .sheet(isPresented: $showsReminders) { RemindersSheet() }
        .confirmationDialog("Delete this meal?", isPresented: $confirmsDelete, titleVisibility: .visible, presenting: pendingDelete) { meal in
            Button("Delete \(meal.name)", role: .destructive) { delete(meal) }
            Button("Cancel", role: .cancel) { pendingDelete = nil }
        } message: { meal in
            Text("\(meal.kcal) kcal comes off \(Formats.relativeDate(day).lowercased()). This cannot be undone.")
        }
        .sensoryFeedback(.success, trigger: saves)
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
        .onChange(of: model.dataGeneration) { day = DateMath.startOfDay(.now) }
    }

    private func emptyLine(for slot: MealSlot) -> String {
        switch slot {
        case .breakfast: "Nothing logged yet. How did the day start?"
        case .lunch: "Nothing logged yet for midday."
        case .dinner: "Nothing logged yet for the evening."
        case .snack: "Bites between meals count too."
        }
    }

    private func delete(_ meal: Meal) {
        pendingDelete = nil
        context.delete(meal)
        try? context.save()
    }
}
