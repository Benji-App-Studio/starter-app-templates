import Foundation

/// Everything that opens over the four pages.
enum AppSheet: Identifiable {
    /// The time the candle should have been lit.
    case lateStart
    /// Right after a fast: how it was, and a wrong end.
    case done(Fast)
    /// Change or delete one fast; nil for a new one that ended on `day`.
    case edit(Fast?, day: Int)
    /// One day on the shelf.
    case day(Int)
    case water
    case meal(MealEntry?, MealSlot)
    case recipe(Recipe)
    /// A new meal that is filled in already.
    case ate(MealDraft)
    case reminders
    case weight
    case body
    case care
    case code

    var id: String {
        switch self {
        case .lateStart: "late"
        case .done(let fast): "done-\(fast.startedAt.timeIntervalSinceReferenceDate)"
        case .edit(let fast, let day): "edit-\(fast?.startedAt.timeIntervalSinceReferenceDate ?? 0)-\(day)"
        case .day(let day): "day-\(day)"
        case .water: "water"
        case .meal(let meal, let slot): "meal-\(meal?.date.timeIntervalSinceReferenceDate ?? 0)-\(slot.rawValue)"
        case .recipe(let recipe): "recipe-\(recipe.id)"
        case .ate(let draft): "ate-\(draft.name)"
        case .reminders: "reminders"
        case .weight: "weight"
        case .body: "body"
        case .care: "care"
        case .code: "code"
        }
    }
}
