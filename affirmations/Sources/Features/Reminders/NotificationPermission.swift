import Foundation

enum NotificationPermission: Equatable {
    case granted
    /// Asked just now and refused.
    case denied
    /// Refused earlier: only the Settings app can change it.
    case needsSettings
    case notAsked
}
