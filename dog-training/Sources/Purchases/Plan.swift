import Foundation

/// A purchasable plan as the paywall shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$29.99".
    let displayPrice: String
    let price: Decimal
    let days: Int
    /// "Best value" or nil; a plan with a trial says "Free trial" instead.
    let badge: String?
    let currencyCode: String
    /// Free days before the first charge, 0 when there is no trial.
    let trialDays: Int

    var pricePerDay: Decimal { days > 0 ? price / Decimal(days) : price }
    var displayPricePerDay: String {
        pricePerDay.formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    var hasTrial: Bool { trialDays > 0 }

    /// "$9.99 every week", "$29.99 every 3 months".
    var priceAndPeriod: String {
        let period = switch days {
        case ..<14: "week"
        case ..<45: "month"
        case 360...: "year"
        default: "\(Int((Double(days) / 30.4).rounded())) months"
        }
        return "\(displayPrice) every \(period)"
    }

    /// What will be charged, and when.
    var billingLine: String {
        hasTrial ? "\(trialDays) days free, then \(priceAndPeriod)" : priceAndPeriod
    }

    static func placeholder(for config: PlanConfig) -> Plan {
        Plan(id: config.id, title: config.title, displayPrice: "$00.00", price: 0, days: config.days,
             badge: config.badge, currencyCode: "USD", trialDays: config.mockTrialDays)
    }
}
