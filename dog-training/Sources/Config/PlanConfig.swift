import Foundation

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the current offering.
    let packageID: String
    let title: String
    /// Length of one billing period in days (7, 91, 182, 365).
    let days: Int
    /// "Best value" or nil. The "Free trial" badge comes from the store's offer.
    var badge: String?
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free days before the first charge in the mock. RevenueCat reads the real offer from the store.
    var mockTrialDays: Int = 0
}
