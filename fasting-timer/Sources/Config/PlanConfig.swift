import Foundation

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the current offering.
    let packageID: String
    let title: String
    /// Length of one billing period in months.
    let months: Int
    /// "BEST VALUE", "MOST POPULAR" or nil.
    var badge: String?
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
}
