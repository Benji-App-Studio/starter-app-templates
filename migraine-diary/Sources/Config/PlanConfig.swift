import Foundation

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the default offering.
    let packageID: String
    let title: String
    /// Shown after the price, e.g. "month".
    let period: String
    /// Length of one billing period, for the per-month price.
    let days: Int
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    var badge: String?
    /// Free days before the first charge, or 0 for none.
    var trialDays = 0
}
