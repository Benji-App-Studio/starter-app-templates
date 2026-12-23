import Foundation

nonisolated struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the current offering.
    let packageID: String
    /// Short name on the plan card: "1 month", "12 months", "lifetime".
    let title: String
    /// Months in one billing period; nil for a one-time purchase.
    let months: Int?
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
}
