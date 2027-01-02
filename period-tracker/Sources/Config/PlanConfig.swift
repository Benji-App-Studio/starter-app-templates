import Foundation

enum PlanID: String, CaseIterable, Sendable { case yearly, weekly }

struct PlanConfig: Identifiable, Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the current offering.
    let packageID: String
    let title: String
    /// "week" or "year"
    let period: String
    /// The price of the practice purchase, when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free days of the practice purchase. Real ones come from the product in the store.
    var trialDays: Int?
}
