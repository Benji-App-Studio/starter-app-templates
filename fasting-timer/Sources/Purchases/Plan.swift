import Foundation

/// A plan as the page shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$79.99".
    let displayPrice: String
    let price: Decimal
    let months: Int
    let currencyCode: String

    /// "$6.67 a month", worked out from the real price. Nil for one month.
    var perMonth: String? {
        guard months > 1, price > 0 else { return nil }
        return (price / Decimal(months)).formatted(.currency(code: currencyCode).precision(.fractionLength(2))) + " a month"
    }

    /// How often it is paid.
    var billing: String {
        switch months {
        case 1: "\(displayPrice) every month"
        case 12: "\(displayPrice) every year"
        default: "\(displayPrice) every \(months) months"
        }
    }

    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0, months: config.months, currencyCode: "USD")
    }
}
