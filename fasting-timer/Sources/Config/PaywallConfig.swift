import Foundation

/// The plans and what Pro adds. Prices here are only for the practice purchase; real prices come from the store.
///
/// RevenueCat: entitlement `pro`; in the default offering the packages `$rc_annual`, `$rc_three_month`, `$rc_monthly`, and
/// `offer_annual` for people with a code.
enum PaywallConfig {
    /// `.custom` shows the built-in page even with a RevenueCat key; `.revenueCat` shows the one designed in the
    /// RevenueCat dashboard when a key is set.
    static let style: PaywallStyle = .custom
    static let plans: [PlanConfig] = [
        PlanConfig(id: .twelveMonths, packageID: "$rc_annual", title: "12 months", months: 12, mockPrice: 79.99),
        PlanConfig(id: .threeMonths, packageID: "$rc_three_month", title: "3 months", months: 3, mockPrice: 29.99),
        PlanConfig(id: .oneMonth, packageID: "$rc_monthly", title: "1 month", months: 1, mockPrice: 12.99),
    ]
    /// Takes the place of the 12 months when a code from `codes` was used.
    static let offer = PlanConfig(id: .offer, packageID: "offer_annual", title: "12 months with code", months: 12, mockPrice: 39.99)
    /// What someone can type under "I have a code". Small or capital letters are the same.
    static let codes = ["LEANHOURS", "FRIEND"]
    /// What Pro adds. Keep it true: each line is something the app locks.
    static func features(care: Bool) -> [String] {
        (care ? [] : ["Candles of 20, 21, 22 and 23 hours"]) + ["Every recipe, now and later", "Your weight of every month"]
    }
}
