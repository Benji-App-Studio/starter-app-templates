import Foundation

struct PlanConfig: Identifiable, Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the current offering.
    let packageID: String
    let title: String
    /// Length of one billing period in months.
    let months: Int
    /// The price of the practice purchase, when no RevenueCat key is set.
    let mockPrice: Decimal
}
