import Foundation

/// A plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$39.99".
    let displayPrice: String
    let price: Decimal
    let period: String
    let trialDays: Int?
    let currencyCode: String

    /// What a yearly plan costs for each month, next to the full price.
    var displayPricePerMonth: String? {
        guard id == .yearly else { return nil }
        return (price / 12).formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// A stand-in with the same shape, shown as grey bars while the real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0,
             period: config.period, trialDays: nil, currencyCode: "USD")
    }
}
