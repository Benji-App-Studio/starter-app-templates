import Foundation

/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
/// screens only talk to `PurchaseStore`.
protocol PurchaseService: AnyObject {
    /// Called once at launch. `onChange` receives entitlement changes the store pushes later.
    func configure(onChange: @escaping (Bool) -> Void)
    func isEntitled() async throws -> Bool
    func plans() async throws -> [Plan]
    func purchase(_ planID: PlanID) async throws -> PurchaseOutcome
    /// The entitlement after restoring.
    func restore() async throws -> Bool
}

/// How a purchase ended when the store reported no error.
enum PurchaseOutcome {
    case purchased, cancelled
    /// Someone else has to approve it first (Ask to Buy).
    case pending
    /// Paid, but the entitlement did not open: the product is not attached to it in RevenueCat.
    case notActive
}

enum PurchaseServiceFactory {
    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked, the mock otherwise.
    static func make() -> any PurchaseService {
        let key = (Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String ?? "")
            .trimmingCharacters(in: .whitespaces)
        #if canImport(RevenueCat)
        if !key.isEmpty {
            return RevenueCatPurchaseService(apiKey: key)
        }
        #endif
        return MockPurchaseService()
    }
}
