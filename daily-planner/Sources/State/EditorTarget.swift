import Foundation

/// What the editor opens on.
enum EditorTarget: Identifiable {
    /// A new thing for a day, at a time if one was tapped.
    case new(day: Date, start: Int?)
    case newInBasket
    /// An existing thing, seen from one day.
    case edit(PlannerTask, day: Date)
    case copy(PlannerTask, day: Date)

    var id: String {
        switch self {
        case .new(let day, let start): "new-\(day.timeIntervalSince1970)-\(start ?? -1)"
        case .newInBasket: "basket"
        case .edit(let task, _): "edit-\(task.id)"
        case .copy(let task, _): "copy-\(task.id)"
        }
    }
}
