import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$49.99".
    let displayPrice: String
    let price: Decimal
    let weeks: Int
    let period: String
    let trialDays: Int?
    let currencyCode: String

    var pricePerWeek: Decimal { weeks > 0 ? price / Decimal(weeks) : price }

    var displayPricePerWeek: String {
        pricePerWeek.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// "61" for 61% off, measured per week against `base`. Nil when there is no saving.
    func percentOff(comparedTo base: Plan?) -> Int? {
        guard let base, base.id != id, base.pricePerWeek > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: pricePerWeek / base.pricePerWeek).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    /// "3 days free trial, then $9.99 per week, auto-renews" or "$9.99 per week, auto-renews".
    var termsLine: String {
        let price = "\(displayPrice) per \(period), auto-renews"
        guard let trialDays else { return price }
        return "\(trialDays) days free trial, then \(price)"
    }

    /// A stand-in card with the configured shape, shown redacted while real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0, weeks: config.weeks,
             period: config.period, trialDays: nil, currencyCode: "USD")
    }
}
