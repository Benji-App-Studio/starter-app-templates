import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$39.99".
    let displayPrice: String
    let price: Decimal
    let period: String
    /// Length of one billing period in days.
    let days: Int
    let currencyCode: String

    /// Price per day, so plans of different lengths compare.
    var pricePerDay: Decimal {
        price / Decimal(max(days, 1))
    }

    var displayPricePerDay: String {
        pricePerDay.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    func formatted(_ amount: Decimal) -> String {
        amount.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// A stand-in row with the configured shape, shown redacted while real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0,
             period: config.period, days: config.days, currencyCode: "USD")
    }
}
