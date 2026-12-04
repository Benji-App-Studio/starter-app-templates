import Foundation

/// What the task sheet is doing: adding a popular pick, adding the person's own task, or editing.
enum TaskEditorMode: Identifiable {
    case pick(PopularPick)
    case custom(String)
    case edit(RoutineTask)

    var id: String {
        switch self {
        case .pick(let pick): "pick-\(pick.id)"
        case .custom(let title): "custom-\(title)"
        case .edit(let task): "edit-\(task.id.uuidString)"
        }
    }

    var isEditing: Bool {
        if case .edit = self { return true }
        return false
    }
}
