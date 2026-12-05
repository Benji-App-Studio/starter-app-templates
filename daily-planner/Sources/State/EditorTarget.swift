import Foundation

/// What the task sheet opens on: a new task (optionally at a day and time, or straight into the
/// inbox), an existing task to edit, or a copy of one.
enum EditorTarget: Identifiable {
    case new(day: Date?, start: Int?)
    case edit(PlannerTask)
    case duplicate(PlannerTask)

    var id: String {
        switch self {
        case .new(let day, let start): "new-\(day?.timeIntervalSince1970 ?? -1)-\(start ?? -1)"
        case .edit(let task): "edit-\(task.id)"
        case .duplicate(let task): "dup-\(task.id)"
        }
    }
}
