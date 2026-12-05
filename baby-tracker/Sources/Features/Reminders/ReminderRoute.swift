import Foundation

enum ReminderRoute: Identifiable {
    case new(ReminderType, recurring: Bool)
    case edit(Reminder)

    var id: String {
        switch self {
        case .new(let type, let recurring): "new.\(type.rawValue).\(recurring)"
        case .edit(let reminder): reminder.id.uuidString
        }
    }
}
