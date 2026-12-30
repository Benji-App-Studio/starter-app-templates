import Foundation

/// How a purchase ended.
enum PurchaseOutcome {
    case unlocked
    case cancelled
    /// Paid or waiting for approval (Ask to Buy), but Premium is not open yet.
    case notUnlocked
}
