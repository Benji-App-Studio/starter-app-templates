import Foundation

/// How a purchase ended, so the page can say the right thing.
enum PurchaseOutcome: Sendable {
    case bought, cancelled
    /// The store waits for somebody, for example a parent who has to approve.
    case waiting
    /// Paid, but the store does not say yet that the subscription is active.
    case paid
}
