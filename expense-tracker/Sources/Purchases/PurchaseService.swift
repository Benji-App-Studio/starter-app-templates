import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$39.99".
    let displayPrice: String
    let price: Decimal
    let period: String
    let trialDays: Int?
    let currencyCode: String

    var isLifetime: Bool { id == .lifetime }

    /// Everything to know before paying, in one line.
    var terms: String {
        if isLifetime { return "One payment of \(displayPrice). No subscription." }
        let price = "\(displayPrice) a \(period)"
        guard let trialDays else { return "\(price). Renews until you cancel." }
        return "\(trialDays) days free, then \(price). Renews until you cancel."
    }

    /// A stand-in row with the configured shape, shown redacted while real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0,
             period: config.period, trialDays: config.trialDays, currencyCode: "USD")
    }
}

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
    /// True when the paywall designed in the RevenueCat dashboard can be shown.
    var supportsDashboardPaywall: Bool { get }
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
