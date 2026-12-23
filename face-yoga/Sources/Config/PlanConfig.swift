import Foundation

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the current offering.
    let packageID: String
    let title: String
    /// Length of one billing period in weeks, for the per-week price.
    let weeks: Int
    /// "per week" or "every 3 months", as in "then $9.99 per week".
    let period: String
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free-trial length the mock shows. Real trials come from the store product.
    var trialDays: Int?
}
