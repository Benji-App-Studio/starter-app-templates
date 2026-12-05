import SwiftUI

/// Meal, start time and the foods tried, each with how much, how it went and how it was made.
struct SolidsForm: View {
    @Bindable var draft: LogDraft
    @State private var picking = false
    @State private var expanded: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ChoiceRow<Meal>(selection: $draft.subtype, size: 58)
            FormGroup {
                DateRow(label: "Start Time", date: $draft.start)
                ValueRow(label: "Food", value: draft.foods.isEmpty ? nil : "\(draft.foods.count) added") { picking = true }
            }
            ForEach(draft.foods) { food in
                FoodCard(food: $draft.foods[id: food.id, fallback: food], isExpanded: expanded == food.name) {
                    withAnimation(Motion.card) { expanded = expanded == food.name ? nil : food.name }
                } remove: {
                    withAnimation(Motion.card) { draft.foods.removeAll { $0.name == food.name } }
                }
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .sheet(isPresented: $picking) {
            FoodPicker(selected: draft.foods.map(\.name)) { names in
                withAnimation(Motion.card) {
                    draft.foods.removeAll { !names.contains($0.name) }
                    for name in names where !draft.foods.contains(where: { $0.name == name }) {
                        let category = FoodsConfig.all.first { $0.name == name }?.category ?? "Food"
                        draft.foods.append(FoodLog(name: name, category: category))
                    }
                    if expanded == nil { expanded = draft.foods.last?.name }
                }
            }
        }
    }
}
