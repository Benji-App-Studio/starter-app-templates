import SwiftUI

/// The parent's meal: which meal, when, and what was eaten.
struct NutritionForm: View {
    @Bindable var draft: LogDraft
    @State private var newFood = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ChoiceRow<Meal>(selection: $draft.subtype, size: 58)
            FormGroup {
                DateRow(label: "Time", date: $draft.start)
                FormRow(label: "Food") {
                    TextField("Rice, salad…", text: $newFood)
                        .multilineTextAlignment(.trailing)
                        .submitLabel(.done)
                        .onSubmit(add)
                    Button("Add", action: add)
                        .font(.headline)
                        .disabled(newFood.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            if !draft.foods.isEmpty {
                FlowLayout {
                    ForEach(draft.foods) { food in
                        Chip(title: food.name, isOn: true) {
                            withAnimation(Motion.quick) { draft.foods.removeAll { $0.name == food.name } }
                        }
                        .accessibilityHint("Removes it")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .animation(Motion.card, value: draft.foods)
    }

    private func add() {
        let name = newFood.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, !draft.foods.contains(where: { $0.name == name }) else { return }
        draft.foods.append(FoodLog(name: name, category: "Food"))
        newFood = ""
    }
}
