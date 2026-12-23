import SwiftUI

/// Meal, start time and the foods tried, each with how much, how it went and how it was made.
struct SolidsForm: View {
    @Bindable var draft: LogDraft
    @State private var picking = false
    @State private var expanded: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        FormGroup {
            ChoiceRow<Meal>(selection: $draft.subtype, size: 52)
                .ledgerSection(vertical: Theme.Spacing.lg)
            LogDateRow(label: "Start Time", date: $draft.start)
            ValueRow(label: "Food", value: draft.foods.isEmpty ? nil : "Edit") { picking = true }
            if !draft.foods.isEmpty {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(draft.foods) { food in
                        FoodCard(food: $draft.foods[id: food.id, fallback: food], isExpanded: expanded == food.name) {
                            withAnimation(Motion.card) { expanded = expanded == food.name ? nil : food.name }
                        }
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    }
                }
                .padding(Theme.Spacing.md)
            }
        }
        .animation(Motion.card, value: draft.foods.map(\.name))
        .navigationDestination(isPresented: $picking) {
            PickList(title: draft.kind.title, tint: draft.kind.tint, addPrompt: "Add Food", section: "Foods",
                     items: FoodsConfig.all.map { PickItem(name: $0.name, detail: $0.category, icon: $0.icon) },
                     selection: foodNames)
        }
    }

    /// The picked names, kept in step with the food cards (new picks get their category, unpicked ones go).
    private var foodNames: Binding<[String]> {
        Binding {
            draft.foods.map(\.name)
        } set: { names in
            draft.foods.removeAll { !names.contains($0.name) }
            for name in names where !draft.foods.contains(where: { $0.name == name }) {
                let category = FoodsConfig.all.first { $0.name == name }?.category ?? "Food"
                draft.foods.append(FoodLog(name: name, category: category))
                expanded = name
            }
        }
    }
}
