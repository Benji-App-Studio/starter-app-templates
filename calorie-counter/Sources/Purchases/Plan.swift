import Foundation

/// A purchasable plan as the price page shows it.
struct Plan: Identifiable, Hashable {
    let id: PlanID
    let title: String
    /// Localized price, e.g. "$39.99".
    let displayPrice: String
    let price: Decimal
    /// "month" or "year".
    let period: String
    /// Free days before the first payment, 0 without a trial or for someone who had it.
    let trialDays: Int
    let currencyCode: String
    let months: Int

    /// Price per month, so yearly plans compare with the monthly one.
    var displayPricePerMonth: String {
        (months > 0 ? price / Decimal(months) : price).formatted(.currency(code: currencyCode).precision(.fractionLength(2)))
    }

    /// What is paid and when, in full, before the button.
    var terms: String {
        let pays = "\(displayPrice) a \(period), renews each \(period) until you cancel."
        return trialDays > 0 ? "\(trialDays.counted("day")) free, then \(pays)" : pays
    }

    /// How much less a year of this plan costs than twelve months of `monthly`, in percent.
    func saving(against monthly: Plan) -> Int {
        guard months == 12, monthly.months == 1, monthly.price > 0 else { return 0 }
        let share = NSDecimalNumber(decimal: price / (monthly.price * 12)).doubleValue
        return max(0, Int(((1 - share) * 100).rounded(.down)))
    }
}
