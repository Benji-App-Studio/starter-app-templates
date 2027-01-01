import Foundation

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the default offering.
    let packageID: String
    let title: String
    /// "month" or "year".
    let period: String
    /// Billing length in months, used for the price per month.
    let months: Int
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free days shown by the mock. Real trials come from the store product.
    var mockTrialDays = 0
    /// Stands behind the price, where the title alone is not enough.
    var detail: String?
}
