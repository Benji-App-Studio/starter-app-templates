/// How a purchase ended when nothing was thrown.
enum PurchaseOutcome {
    case active, cancelled
    /// The store took the purchase, but Pro is not on yet.
    case notActive
}
