import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$79.99".
    let displayPrice: String
    let price: Decimal
    let months: Int
    let badge: String?
    let currencyCode: String

    private var weeks: Decimal { Decimal(months) * 52 / 12 }

    var pricePerWeek: Decimal { weeks > 0 ? price / weeks : price }
    var pricePerMonth: Decimal { months > 0 ? price / Decimal(months) : price }

    var displayPricePerWeek: String { format(pricePerWeek) }
    var displayPricePerMonth: String { format(pricePerMonth) }

    /// "50" for 50% off, measured per week against `base`. Nil when there is no saving.
    func percentOff(comparedTo base: Plan?) -> Int? {
        guard let base, base.id != id, base.pricePerWeek > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: pricePerWeek / base.pricePerWeek).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var billingLine: String {
        switch months {
        case 1: "\(displayPrice) billed every month"
        case 12: "\(displayPrice) billed every year"
        default: "\(displayPrice) billed every \(months) months"
        }
    }

    private func format(_ value: Decimal) -> String {
        value.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0, months: config.months,
             badge: config.badge, currencyCode: "USD")
    }
}
