import SwiftUI

/// Meal, start time and the foods tried, each with how much, how it went and how it was made.
struct SolidsForm: View {
    @Bindable var draft: LogDraft
    @State private var picking = false
    @State private var expanded: String?

    var body: some View {
        FormGroup {
            ChoiceRow<Meal>(selection: $draft.subtype, size: 52)
                .formBlock(vertical: Theme.Spacing.lg)
            LogDateRow(label: "Start time", date: $draft.start)
            ValueRow(label: "Food", value: draft.foods.isEmpty ? nil : "Edit") { picking = true }
            if !draft.foods.isEmpty {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(draft.foods) { food in
                        FoodCard(food: $draft.foods[id: food.id, fallback: food], isExpanded: expanded == food.name) {
                            withAnimation(Motion.card) { expanded = expanded == food.name ? nil : food.name }
                        }
                        .transition(Unfold())
                    }
                }
                .padding(Theme.Spacing.md)
            }
        }
        .animation(Motion.card, value: draft.foods.map(\.name))
        // The food picked last is open, ready for how much and how it went.
        .onChange(of: draft.foodNames) { old, new in expanded = new.last { !old.contains($0) } ?? expanded }
        .navigationDestination(isPresented: $picking) {
            PickList(title: draft.kind.title, addPrompt: "Add food", section: "Foods",
                     items: FoodsConfig.all.map { PickItem(name: $0.name, detail: $0.category, icon: $0.icon) },
                     selection: $draft.foodNames)
        }
    }
}
