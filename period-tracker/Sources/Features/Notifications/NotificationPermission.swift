import Foundation

/// Where notification permission stands. Read without asking; only the onboarding warm-up and the
/// reminder toggles ask.
enum NotificationPermission {
    case granted
    /// iOS has not asked yet; the system prompt can still be shown.
    case notAsked
    /// Declined just now in the system prompt.
    case denied
    /// Declined before; iOS will not ask again, so only the system Settings can turn it on.
    case needsSettings
}
