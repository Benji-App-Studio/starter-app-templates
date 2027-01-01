import SwiftData
import SwiftUI

/// Change the amount or the meal of a logged food, or take it back.
struct LogSheet: View {
    let log: FoodLog
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var logs: [FoodLog]
    @State private var meal: Meal
    /// The food as it was when the sheet opened.
    @State private var food: Food
    @State private var isGone = false

    init(log: FoodLog) {
        self.log = log
        let day = log.day
        _logs = Query(filter: #Predicate { $0.day == day })
        _meal = State(initialValue: log.meal)
        _food = State(initialValue: log.food)
    }

    var body: some View {
        NavigationStack {
            FoodDetailView(food: food, servings: isGone ? 1 : log.servings, eaten: others, button: "Save", onRemove: remove) { servings in
                log.setServings(servings)
                log.mealID = meal.rawValue
                try? context.save()
                dismiss()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Picker("Meal", selection: $meal) { ForEach(Meal.allCases) { Text($0.label).tag($0) } }
                        .pickerStyle(.menu)
                }
            }
            .tint(Theme.ink)
        }
        .presentationBackground(Theme.page)
        .presentationCornerRadius(Theme.Radius.sheet)
    }

    private var others: Int { isGone ? 0 : logs.reduce(0) { $0 + $1.calories } - log.calories }

    private func remove() {
        isGone = true
        context.delete(log)
        try? context.save()
        dismiss()
    }
}
