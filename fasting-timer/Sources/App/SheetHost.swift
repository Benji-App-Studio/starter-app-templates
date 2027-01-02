import SwiftUI

/// Builds the sheet that is open.
struct SheetHost: View {
    let sheet: AppSheet
    let book: FastBook

    var body: some View {
        switch sheet {
        case .lateStart: LateStartView()
        case .done(let fast): DoneView(fast: fast)
        case .edit(let fast, let day): FastEditor(fast: fast, day: day, book: book)
        case .day(let day): DayView(number: day, book: book)
        case .water: WaterView()
        case .meal(let meal, let slot): MealEditor(meal: meal, slot: slot)
        case .ate(let draft): MealEditor(meal: nil, slot: draft.slot, filled: draft)
        case .recipe(let recipe): RecipeView(recipe: recipe)
        case .reminders: RemindersView()
        case .weight: WeightEditor()
        case .body: BodyView()
        case .care: CareView()
        case .code: CodeView()
        }
    }
}
