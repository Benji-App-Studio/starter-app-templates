import SwiftData
import SwiftUI

/// Add a meal to a slot: type it in, or pick a favourite or a recent meal to log it again.
struct AddMealSheet: View {
    let slot: MealSlot

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \MealEntry.date, order: .reverse) private var history: [MealEntry]
    @State private var draft = MealDraft()
    @State private var saves = 0
    @FocusState private var focused: Field?

    private enum Field { case name, kcal, carbs, protein, fat }

    /// One entry per name: favourites first, then the most recent.
    private var quickPicks: [MealEntry] {
        var seen = Set<String>()
        let ordered = history.filter(\.isFavorite) + history
        return ordered.filter { seen.insert($0.name.lowercased()).inserted }.prefix(8).map(\.self)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("New meal") {
                    TextField("What did you eat?", text: $draft.name)
                        .focused($focused, equals: .name)
                    LabeledContent("Calories") {
                        TextField("0", text: $draft.kilocalories).keyboardType(.numberPad).multilineTextAlignment(.trailing)
                            .focused($focused, equals: .kcal)
                    }
                    LabeledContent("Carbs (g)") {
                        TextField("0", text: $draft.carbs).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Protein (g)") {
                        TextField("0", text: $draft.protein).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Fat (g)") {
                        TextField("0", text: $draft.fat).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                }
                if !quickPicks.isEmpty {
                    Section("Favourites and recent") {
                        ForEach(quickPicks) { meal in
                            Button { relog(meal) } label: {
                                HStack {
                                    if meal.isFavorite {
                                        Image(systemName: "heart.fill").foregroundStyle(Theme.danger).accessibilityLabel("Favourite")
                                    }
                                    Text(meal.name).foregroundStyle(Theme.ink)
                                    Spacer()
                                    Text("\(meal.kilocalories) kcal").foregroundStyle(Theme.muted).monospacedDigit()
                                    Image(systemName: "plus.circle.fill").foregroundStyle(Theme.accent)
                                }
                            }
                        }
                    }
                }
            }
            .tint(Theme.accent)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Add to \(slot.title)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark", action: save)
                        .disabled(!draft.isValid)
                }
            }
            .sensoryFeedback(.success, trigger: saves)
            .onAppear { focused = .name }
        }
    }

    private func save() {
        guard let kcal = draft.kcal else { return }
        context.insert(MealEntry(date: .now, slot: slot, name: draft.name.trimmingCharacters(in: .whitespaces), kilocalories: kcal,
                                 carbs: MealDraft.grams(draft.carbs), protein: MealDraft.grams(draft.protein), fat: MealDraft.grams(draft.fat)))
        try? context.save()
        saves += 1
        dismiss()
    }

    private func relog(_ meal: MealEntry) {
        context.insert(MealEntry(date: .now, slot: slot, name: meal.name, portion: meal.portion, kilocalories: meal.kilocalories,
                                 carbs: meal.carbs, protein: meal.protein, fat: meal.fat))
        try? context.save()
        saves += 1
        dismiss()
    }
}
