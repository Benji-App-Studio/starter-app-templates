import Foundation

/// Where notification permission stands for end-of-session alerts.
enum AlertPermission {
    case granted
    /// iOS has not asked yet; the system prompt can still be shown.
    case notAsked
    /// Declined just now in the system prompt.
    case denied
    /// Declined before; iOS will not ask again, so only the system Settings can turn it on.
    case needsSettings
}
