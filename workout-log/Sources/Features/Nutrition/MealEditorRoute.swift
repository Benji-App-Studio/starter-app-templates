import SwiftData

/// What the meal sheet opens on: a new meal in a slot, or an existing meal to edit.
enum MealEditorRoute: Identifiable {
    case new(MealSlot)
    case edit(Meal)

    var id: String {
        switch self {
        case .new(let slot): "new-\(slot.rawValue)"
        case .edit(let meal): "edit-\(String(describing: meal.persistentModelID))"
        }
    }
}
