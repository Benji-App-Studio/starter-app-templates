import Foundation

/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
/// screens only talk to `PurchaseStore`.
protocol PurchaseService: AnyObject {
    /// Called once at launch. `onChange` receives entitlement changes the store pushes later.
    func configure(onChange: @escaping (Bool) -> Void)
    func isEntitled() async throws -> Bool
    func plans() async throws -> [Plan]
    /// True when the purchase went through, false when the person cancelled.
    func purchase(_ planID: PlanID) async throws -> Bool
    /// The entitlement after restoring.
    func restore() async throws -> Bool
    /// True when the paywall designed in the RevenueCat dashboard can be shown.
    var supportsDashboardPaywall: Bool { get }
}
