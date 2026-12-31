import SwiftUI

/// The parent's meal: which meal, when, and what was eaten (typed in on a pushed list).
struct NutritionForm: View {
    @Bindable var draft: LogDraft
    @State private var picking = false

    var body: some View {
        FormGroup {
            ChoiceRow<Meal>(selection: $draft.subtype, size: 52)
                .formBlock(vertical: Theme.Spacing.lg)
            LogDateRow(label: "Start time", date: $draft.start)
            ValueRow(label: "Food", value: draft.foods.isEmpty ? nil : "Edit") { picking = true }
            ForEach(draft.foods) { food in
                RemovableRow(title: food.name) {
                    draft.foods.removeAll { $0.name == food.name }
                }
            }
        }
        .animation(Motion.card, value: draft.foods)
        .navigationDestination(isPresented: $picking) {
            PickList(title: draft.kind.title, addPrompt: "Add food", section: "Foods",
                     items: [], selection: $draft.foodNames)
        }
    }
}
