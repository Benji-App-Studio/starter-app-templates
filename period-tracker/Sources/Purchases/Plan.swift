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

    /// Price for one week, so the two plans can be compared.
    var perWeek: String? {
        guard id == .yearly else { return nil }
        return (price / 52).formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// "$39.99 a year"
    var billing: String { "\(displayPrice) a \(period)" }

    /// A stand-in with the same shape while the real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0, period: config.period, trialDays: config.trialDays, currencyCode: "USD")
    }
}
