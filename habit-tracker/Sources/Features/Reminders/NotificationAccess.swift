import Foundation

/// Where notification permission stands, as the reminder screens need it.
enum NotificationAccess {
    /// The system prompt has not been shown yet: show the pre-prompt first.
    case notAsked
    /// Notifications can be delivered.
    case allowed
    /// The person turned them off; only iOS Settings can turn them back on.
    case denied
}
