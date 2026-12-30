import Foundation

/// How a purchase ended.
enum PurchaseOutcome {
    case unlocked, cancelled
    /// The store took it, but the entitlement is not active yet (Ask to Buy, or a slow receipt).
    case notUnlocked
}
