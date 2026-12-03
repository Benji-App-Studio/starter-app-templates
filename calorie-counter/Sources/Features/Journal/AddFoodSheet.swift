import SwiftData
import SwiftUI

/// "+" on a meal: a mint header with the meal's name and the mode chips, then search over the
/// built-in foods, foods logged before, or a quick entry by calories.
struct AddFoodSheet: View {
    let meal: Meal
    let day: Int
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(sort: \FoodLog.createdAt, order: .reverse) private var history: [FoodLog]
    @State private var mode = AddFoodMode.search
    @State private var query = ""
    @State private var picked: Food?
    @State private var quickName = ""
    @State private var quickCalories = ""

    private var results: [Food] {
        let text = query.trimmingCharacters(in: .whitespaces)
        return text.isEmpty ? FoodCatalog.foods : FoodCatalog.foods.filter { $0.name.localizedStandardContains(text) }
    }

    /// Distinct foods logged before, newest first, as catalog-shaped rows.
    private var recent: [Food] {
        var seen = Set<String>()
        return history.compactMap { log in
            guard seen.insert(log.name).inserted else { return nil }
            let s = max(log.servings, 0.01)
            return Food(id: "recent-\(log.name)", name: log.name, serving: "1 serving",
                        calories: Int(Double(log.calories) / s), protein: log.protein / s, carbs: log.carbs / s, fat: log.fat / s)
        }
        .prefix(30).map(\.self)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(AddFoodMode.allCases) { item in
                            Button(item.rawValue, systemImage: item.systemImage) { mode = item }
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(mode == item ? Theme.onButton : Theme.ink)
                                .padding(.horizontal, Theme.Spacing.sm)
                                .frame(minHeight: 40)
                                .background(mode == item ? Theme.button : Theme.surface, in: .capsule)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                }
                .scrollIndicators(.hidden)
                .background(Theme.mint)
                content
            }
            .navigationTitle(meal.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.mint, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .sheet(item: $picked) { food in
                FoodDetailSheet(food: food, meal: meal, day: day) { dismiss() }
            }
        }
    }

    @ViewBuilder private var content: some View {
        switch mode {
        case .search:
            Group {
                if results.isEmpty {
                    ContentUnavailableView {
                        Label("No match for “\(query)”", systemImage: "magnifyingglass")
                    } description: {
                        Text("Add it with its calories instead.")
                    } actions: {
                        Button("Quick add “\(query)”") {
                            quickName = query
                            mode = .quickAdd
                        }
                        .buttonStyle(.primary)
                    }
                } else {
                    foodList(results)
                }
            }
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search a food")
        case .recent:
            if recent.isEmpty {
                ContentUnavailableView("No foods yet", systemImage: "clock", description: Text("Foods you log show up here for one-tap adding."))
            } else {
                foodList(recent)
            }
        case .quickAdd:
            quickAdd
        }
    }

    private func foodList(_ foods: [Food]) -> some View {
        List(foods) { food in
            HStack {
                Button { picked = food } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(food.name)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                        Text("\(food.serving) · \(food.calories) Cal")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                Button("Add \(food.name)", systemImage: "plus.circle.fill") { add(food, servings: 1) }
                    .labelStyle(.iconOnly)
                    .font(.title2)
                    .foregroundStyle(Theme.accent)
                    .buttonStyle(.borderless)
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
            }
        }
        .listStyle(.plain)
    }

    private var quickAdd: some View {
        Form {
            TextField("What did you eat?", text: $quickName)
            TextField("Calories", text: $quickCalories)
                .keyboardType(.numberPad)
            Button("Add to \(meal.label)") {
                let calories = Int(quickCalories) ?? 0
                let name = quickName.trimmingCharacters(in: .whitespaces)
                add(Food(id: "quick", name: name.isEmpty ? "Quick add" : name, serving: "1", calories: calories, protein: 0, carbs: 0, fat: 0), servings: 1)
            }
            .disabled((Int(quickCalories) ?? 0) <= 0)
        }
        .scrollContentBackground(.hidden)
    }

    private func add(_ food: Food, servings: Double) {
        context.insert(FoodLog(day: day, meal: meal, name: food.name, servings: servings,
                               calories: Int((Double(food.calories) * servings).rounded()),
                               protein: food.protein * servings, carbs: food.carbs * servings, fat: food.fat * servings))
        dismiss()
    }
}
