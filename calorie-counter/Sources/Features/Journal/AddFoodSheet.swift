import SwiftData
import SwiftUI

/// "+" on a meal: a mint header with the meal, its calories so far and a bar, icon chips for the
/// modes, then search over the built-in foods, foods logged before, or a quick entry by calories.
/// Adding keeps the sheet open, so a whole meal goes in at once; Done closes it.
struct AddFoodSheet: View {
    let meal: Meal
    let day: Int
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \FoodLog.createdAt, order: .reverse) private var history: [FoodLog]
    @State private var mode = AddFoodMode.search
    @State private var query = ""
    @State private var picked: Food?
    @State private var quickName = ""
    @State private var quickCalories = ""
    @State private var added = 0
    @State private var lastAdded: String?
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

    private var eaten: Int {
        history.lazy.filter { $0.day == day && $0.meal == meal }.reduce(0) { $0 + $1.calories }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            VStack(spacing: 0) {
                chips
                content
            }
            .background(Theme.paper, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.card,
                                                                topTrailingRadius: Theme.Radius.card))
        }
        .background(Theme.mint.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            if let lastAdded {
                Label("\(lastAdded) added", systemImage: "checkmark.circle.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.onButton)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 40)
                    .background(Theme.button, in: .capsule)
                    .padding(.bottom, Theme.Spacing.lg)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .id(added)
            }
        }
        .animation(reduceMotion ? nil : Motion.quick, value: added)
        .sensoryFeedback(.selection, trigger: mode)
        .sensoryFeedback(.success, trigger: added)
        .task(id: added) {
            guard added > 0 else { return }
            try? await Task.sleep(for: .seconds(1.6))
            lastAdded = nil
        }
        .sheet(item: $picked) { food in
            FoodDetailSheet(food: food, meal: meal, day: day) { didAdd(food.name) }
        }
    }

    /// The meal in a white circle, calories so far over its share with a short bar, and Close (or
    /// Done with a count once something went in).
    private var header: some View {
        let budget = meal.budget(of: model.dailyTarget)
        return HStack(spacing: Theme.Spacing.sm) {
            Art("meal-\(meal.rawValue)", height: 30)
                .frame(width: 44, height: 44)
                .background(Theme.surface, in: .circle)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(meal.label)
                    .font(Theme.Typeface.lead.weight(.bold))
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(eaten) / \(budget) Cal")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.body)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Capsule()
                    .fill(Theme.surface)
                    .frame(width: 64, height: 6)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(Theme.leaf)
                            .frame(width: 64 * min(budget > 0 ? Double(eaten) / Double(budget) : 0, 1))
                    }
                    .accessibilityHidden(true)
            }
            Spacer()
            if added > 0 {
                Button { dismiss() } label: {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text("\(added)")
                            .font(Theme.Typeface.caption.weight(.bold))
                            .foregroundStyle(Theme.button)
                            .frame(minWidth: 20, minHeight: 20)
                            .background(Theme.onButton, in: .circle)
                        Text("Done")
                    }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.onButton)
                }
                .buttonStyle(PillButtonStyle(fill: Theme.button, horizontalPadding: Theme.Spacing.sm))
                .accessibilityLabel("Done, \(added) added")
                .transition(.opacity)
            } else {
                IconButton(title: "Close", systemImage: "xmark") { dismiss() }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.md)
        .animation(Motion.quick, value: added > 0)
    }

    /// Outlined capsules with only an icon inside and the name underneath; the picked one fills.
    private var chips: some View {
        HStack(spacing: Theme.Spacing.lg) {
            ForEach(AddFoodMode.allCases) { item in
                let isOn = mode == item
                Button { mode = item } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: item.systemImage)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .frame(width: 64, height: 34)
                            .background(isOn ? Theme.leaf.opacity(0.25) : Theme.surface, in: .capsule)
                            .overlay(Capsule().strokeBorder(isOn ? Theme.leaf : Theme.hairline, lineWidth: 1.5))
                        Text(item.rawValue)
                            .font(isOn ? Theme.Typeface.footnote.weight(.bold) : Theme.Typeface.footnote)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(item.rawValue)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.md)
    }

    /// A full-width capsule field, so search reads as the main thing to do.
    private var searchField: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.muted)
            TextField("Search for a food", text: $query)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button("Clear", systemImage: "xmark.circle.fill") { query = "" }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.target - Theme.Spacing.xs, height: Theme.Size.target - Theme.Spacing.xs)
            }
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xxs)
        .frame(minHeight: Theme.Size.target)
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.field).strokeBorder(Theme.ink.opacity(0.6), lineWidth: 1.5))
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
    }

    @ViewBuilder private var content: some View {
        switch mode {
        case .search:
            VStack(spacing: 0) {
                searchField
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
            HStack(spacing: Theme.Spacing.sm) {
                Button { picked = food } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(food.name)
                            .font(Theme.Typeface.bodyBold)
                            .foregroundStyle(Theme.ink)
                        HStack(spacing: Theme.Spacing.xxs) {
                            Circle().fill(Theme.leaf).frame(width: 7, height: 7)
                            Text("\(food.calories) Cal, \(food.serving)")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.body)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                Button { add(food, servings: 1) } label: {
                    Image(systemName: "plus")
                        .font(.callout.weight(.bold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 30, height: 30)
                        .overlay(Circle().strokeBorder(Theme.ink, lineWidth: 2))
                        .frame(width: Theme.Size.target, height: Theme.Size.target)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Add \(food.name)")
            }
            .listRowBackground(Theme.paper)
        }
        .listStyle(.plain)
        .scrollDismissesKeyboard(.immediately)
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
        didAdd(food.name)
    }

    private func didAdd(_ name: String) {
        lastAdded = name
        added += 1
        quickName = ""
        quickCalories = ""
    }
}
