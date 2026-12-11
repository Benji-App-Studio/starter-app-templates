import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$39.99".
    let displayPrice: String
    let price: Decimal
    let period: String
    /// Length of the introductory offer in days, if the plan has one.
    let introDays: Int?
    /// What the introductory offer costs in total: 0 for a free trial.
    let introPrice: Decimal?
    let currencyCode: String

    /// Days of free trial, when the introductory offer is free.
    var trialDays: Int? {
        introPrice == 0 ? introDays : nil
    }

    /// The introductory price as text, e.g. "$0.00" or "$3.99".
    var displayIntroPrice: String? {
        introPrice?.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// Price per week, so a yearly plan can be compared with the weekly one.
    var pricePerWeek: Decimal {
        switch id {
        case .weekly: price
        case .yearly: price / 52
        }
    }

    var displayPricePerWeek: String {
        pricePerWeek.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// A stand-in row with the configured shape, shown redacted while real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0,
             period: config.period, introDays: nil, introPrice: nil, currencyCode: "USD")
    }
}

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
