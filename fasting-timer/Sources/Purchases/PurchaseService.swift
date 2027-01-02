import Foundation

/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it; screens only talk
/// to `PurchaseStore`.
protocol PurchaseService: AnyObject {
    /// Called once at launch. `onChange` receives changes that the store pushes later.
    func configure(onChange: @escaping (Bool) -> Void)
    func isEntitled() async throws -> Bool
    func plans() async throws -> [Plan]
    func purchase(_ planID: PlanID) async throws -> PurchaseResult
    /// Whether Pro is active after restoring.
    func restore() async throws -> Bool
    /// True when the page designed in the RevenueCat dashboard can be shown.
    var supportsDashboardPaywall: Bool { get }
}

enum PurchaseResult {
    case active
    case cancelled
    /// Somebody else has to approve it first, or the bank has to confirm it.
    case pending
}
