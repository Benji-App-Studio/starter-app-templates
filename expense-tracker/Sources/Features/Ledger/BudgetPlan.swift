import Foundation

/// The starting budget built from the onboarding answers. The category the person spends most on
/// takes 30%; the others share the rest in their usual proportions.
nonisolated struct BudgetPlan: Hashable, Sendable {
    let monthlyCents: Int
    let startDay: Int
    let topCategoryID: String
    /// One limit per category, in `SpendingCategory.all` order; they add up to `monthlyCents`.
    let limits: [CategoryLimit]

    /// Monthly budget behind each `budget` answer, in cents.
    static let budgetBands: [String: Int] = [
        "under-1000": 80_000,
        "1000-2000": 150_000,
        "2000-3500": 275_000,
        "over-3500": 400_000,
    ]

    /// Reset day behind each `payday` answer.
    static let paydayStartDays: [String: Int] = [
        "first": 1,
        "fifteenth": 15,
        "twenty-fifth": 25,
        "unsure": 1,
    ]

    static let defaultMonthlyCents = 150_000
    static let topCategoryWeight = 30.0
    /// Limits are rounded to whole tens of the currency.
    static let roundToCents = 1_000.0

    init(answers: [String: String]) {
        let monthly = Self.budgetBands[answers["budget"] ?? ""] ?? Self.defaultMonthlyCents
        let top = SpendingCategory.byID(answers["topCategory"] ?? "food")
        let restScale = (100 - Self.topCategoryWeight) / (100 - top.weight)

        var limits = SpendingCategory.all.map { category in
            let weight = category.id == top.id ? Self.topCategoryWeight : category.weight * restScale
            let exact = Double(monthly) * weight / 100
            return CategoryLimit(categoryID: category.id, limitCents: Int(Self.roundHalfUp(exact / Self.roundToCents) * Self.roundToCents))
        }

        // Rounding each line leaves a remainder; "Other" absorbs it so the total is exact.
        if let otherIndex = limits.firstIndex(where: { $0.categoryID == "other" }) {
            let assigned = limits.reduce(0) { $0 + $1.limitCents } - limits[otherIndex].limitCents
            limits[otherIndex].limitCents = max(0, monthly - assigned)
        }

        monthlyCents = monthly
        startDay = Self.paydayStartDays[answers["payday"] ?? ""] ?? 1
        topCategoryID = top.id
        self.limits = limits
    }

    /// The three largest limits, biggest first; ties keep category order.
    var biggestLimits: [CategoryLimit] {
        Array(limits.enumerated().sorted { lhs, rhs in
            lhs.element.limitCents != rhs.element.limitCents
                ? lhs.element.limitCents > rhs.element.limitCents
                : lhs.offset < rhs.offset
        }.prefix(3).map(\.element))
    }

    /// Matches JavaScript's `Math.round` for the positive values used here.
    static func roundHalfUp(_ value: Double) -> Double {
        (value + 0.5).rounded(.down)
    }
}
