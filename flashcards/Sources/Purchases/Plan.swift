import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$14.99".
    let displayPrice: String
    let price: Decimal
    let period: String
    let trialDays: Int?
    let currencyCode: String

    /// Price per month, so the yearly plan can be compared with the monthly one. Nil for lifetime.
    var pricePerMonth: Decimal? {
        switch id {
        case .monthly: price
        case .yearly: price / 12
        case .lifetime: nil
        }
    }

    var displayPricePerMonth: String? {
        pricePerMonth?.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// What is paid and when, in one line under the button.
    var terms: String {
        switch (id, trialDays) {
        case (.lifetime, _): "One payment of \(displayPrice). No subscription."
        case (_, let days?): "\(days) days free, then \(displayPrice) a \(period). Cancel any time."
        default: "\(displayPrice) a \(period). Cancel any time."
        }
    }

    /// A stand-in tile with the configured shape, shown redacted while real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0,
             period: config.period, trialDays: config.trialDays, currencyCode: "USD")
    }
}
