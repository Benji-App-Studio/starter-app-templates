import Foundation

/// The outcome of turning on end-of-session alerts.
enum AlertPermission {
    case granted
    /// Declined just now.
    case denied
    /// Declined before; iOS will not ask again, so the system Settings must be opened.
    case needsSettings
}
