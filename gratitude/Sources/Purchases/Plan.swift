import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$29.99".
    let displayPrice: String
    let price: Decimal
    let period: String
    let trialDays: Int?
    let currencyCode: String

    /// The price spread over a month, two decimals, for the small print and the plan list.
    var displayPricePerMonth: String {
        let monthly = id == .yearly ? price / 12 : price
        return monthly.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// A stand-in row with the configured shape, shown redacted while real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0,
             period: config.period, trialDays: nil, currencyCode: "USD")
    }
}
