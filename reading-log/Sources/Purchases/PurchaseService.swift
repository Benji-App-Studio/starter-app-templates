import Foundation

/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
/// screens only talk to `PurchaseStore`.
protocol PurchaseService: AnyObject {
    /// Called once at launch. `onChange` receives entitlement changes the store pushes later.
    func configure(onChange: @escaping (Bool) -> Void)
    func isEntitled() async throws -> Bool
    /// The three plans and the one-time offer.
    func plans() async throws -> [Plan]
    /// True when the purchase went through, false when the person cancelled.
    func purchase(_ planID: PlanID) async throws -> Bool
    /// The entitlement after restoring.
    func restore() async throws -> Bool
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
