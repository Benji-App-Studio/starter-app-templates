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

    /// A stand-in row with the configured shape (trial included), shown redacted while real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0,
             period: config.period, trialDays: config.trialDays, currencyCode: "USD")
    }
}
