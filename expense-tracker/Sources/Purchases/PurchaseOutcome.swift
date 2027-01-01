/// How a purchase ended when it did not throw.
enum PurchaseOutcome {
    case unlocked, cancelled
    /// Paid or waiting for approval, but Premium is not active yet.
    case pending
}
