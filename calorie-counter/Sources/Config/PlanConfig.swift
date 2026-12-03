import Foundation

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the default offering.
    let packageID: String
    let title: String
    /// Shown per period, e.g. "month" or "year".
    let period: String
    /// Billing length in months, used for the "/ mo" figure.
    let months: Int
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// The tab fused to the card's corner, e.g. "Best value".
    var badge: String?
    /// Shown on the main paywall; the rest only appear under "View all plans".
    var onMainPaywall = true
}
