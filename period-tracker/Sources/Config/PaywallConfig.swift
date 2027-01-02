import Foundation

/// The plans and what Pro adds. Prices here are only for the practice purchase; real prices come from the store.
///
/// RevenueCat: entitlement `pro`; in the default offering the packages `$rc_annual` and `$rc_weekly`.
enum PaywallConfig {
    /// `.custom` shows the built-in page even with a RevenueCat key; `.revenueCat` shows the one designed in the
    /// RevenueCat dashboard when a key is set.
    static let style: PaywallStyle = .custom
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7),
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
    ]
    /// Keep it true: each line is something that the app locks.
    static let features = ["Every routine with Posy", "The page for your doctor, ready to send"]
    static let freeLine = "Your flower, the calendar, your herbarium and the reminders are free and stay free."
}
