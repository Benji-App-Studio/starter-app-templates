import Foundation

/// What a store backend provides. `RevenueCatPurchaseService`, `MockPurchaseService` and `NoPurchaseService` implement it;
/// screens only talk to `PurchaseStore`.
protocol PurchaseService: AnyObject {
    /// Called once at launch. `onChange` receives entitlement changes the store pushes later.
    func configure(onChange: @escaping (Bool) -> Void)
    func isEntitled() async throws -> Bool
    func plans() async throws -> [Plan]
    func purchase(_ planID: PlanID) async throws -> PurchaseOutcome
    /// The entitlement after restoring.
    func restore() async throws -> Bool
    /// True when the paywall designed in the RevenueCat dashboard can be shown.
    var supportsDashboardPaywall: Bool { get }
}
