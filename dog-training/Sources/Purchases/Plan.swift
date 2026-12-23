import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$29.99".
    let displayPrice: String
    let price: Decimal
    let days: Int
    let badge: String?
    let currencyCode: String
    /// Free days before the first charge, 0 when there is no trial.
    let trialDays: Int

    var pricePerDay: Decimal { days > 0 ? price / Decimal(days) : price }
    var displayPricePerDay: String {
        pricePerDay.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    var hasTrial: Bool { trialDays > 0 }

    /// "Then $9.99 / week" under a trial; the total otherwise.
    var billingLine: String {
        switch days {
        case 7: hasTrial ? "\(trialDays) days free, then \(displayPrice) / week" : "\(displayPrice) / week"
        case 365: "\(displayPrice) billed every year"
        default: "\(displayPrice) billed every \(days / 30) months"
        }
    }

    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0, days: config.days,
             badge: config.badge, currencyCode: "USD", trialDays: config.mockTrialDays)
    }
}
