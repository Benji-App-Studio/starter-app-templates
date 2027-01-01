import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$9.99".
    let displayPrice: String
    let price: Decimal
    let trialDays: Int?
    let currencyCode: String

    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0, trialDays: config.trialDays, currencyCode: "USD")
    }
}
