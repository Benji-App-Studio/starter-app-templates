import Foundation

/// What asking for notification permission came back with.
enum ReminderPermission {
    case granted
    /// Turned down just now.
    case denied
    /// Turned down before; iOS will not ask again, so only the Settings app can change it.
    case needsSettings
}
