import Foundation

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the current offering.
    let packageID: String
    let title: String
    /// Length of one billing period in days (7, 90, 180, 365).
    let days: Int
    /// "FREE TRIAL", "BEST VALUE" or nil.
    var badge: String?
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free days before the first charge in the mock. RevenueCat reads the real offer from the store.
    var mockTrialDays: Int = 0
}
