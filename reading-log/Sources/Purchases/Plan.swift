import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$29.99".
    let displayPrice: String
    let price: Decimal
    /// Months in one billing period; nil for a one-time purchase.
    let months: Int?
    let currencyCode: String

    var pricePerMonth: Decimal? {
        months.map { price / Decimal($0) }
    }

    var displayPricePerMonth: String? {
        pricePerMonth?.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// "$9.99/mo", "$29.99/yr" or the plain price for a one-time purchase.
    var priceLine: String {
        switch months {
        case 1: "\(displayPrice)/mo"
        case 12: "\(displayPrice)/yr"
        case let months?: "\(displayPrice)/\(months) mo"
        case nil: displayPrice
        }
    }

    /// The sentence under the plan cards for the selected plan.
    var billingLine: String {
        switch months {
        case 1: "Monthly payment. Cancel anytime."
        case 12:
            if let perMonth = displayPricePerMonth { "Yearly payment. That's \(perMonth) per month." } else { "Yearly payment." }
        case .some: "Billed every period. Cancel anytime."
        case nil: "One payment. Yours for good."
        }
    }

    /// Whole percent saved against paying `other` (a shorter plan) for the same time.
    func percentOff(comparedTo other: Plan?) -> Int? {
        guard let other, let mine = pricePerMonth, let theirs = other.pricePerMonth, theirs > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: mine / theirs).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    /// A stand-in card with the configured shape, shown redacted while real prices load.
    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0, months: config.months, currencyCode: "USD")
    }
}
