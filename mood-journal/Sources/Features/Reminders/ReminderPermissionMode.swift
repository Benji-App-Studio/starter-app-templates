import Foundation

/// What the reminder pre-prompt is asking for.
enum ReminderPermissionMode: Identifiable {
    /// Notifications were never asked for: "Allow notifications" shows the system prompt.
    case ask
    /// Notifications are allowed and the reminder is off: "Turn on reminder" schedules it.
    case confirm
    /// The person said no to notifications: only iOS Settings can change that.
    case denied

    var id: Self { self }

    /// The mode for a reminder about to be turned on, given where permission stands.
    init(access: ReminderAccess) {
        switch access {
        case .notAsked: self = .ask
        case .allowed: self = .confirm
        case .denied: self = .denied
        }
    }
}
