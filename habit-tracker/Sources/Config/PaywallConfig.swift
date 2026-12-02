import Foundation

/// Paywall copy and plans. The headline is personalised with the number of habits the onboarding
/// plan created; `headline` is used when there are none.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Keep every streak alive"
    /// Follows the line about the check-in time.
    static let subheadline = "Try it all free for a week."
    static let benefits: [Benefit] = [
        Benefit(symbol: "infinity", text: "Unlimited habits, on the days you pick"),
        Benefit(symbol: "square.grid.3x3.fill", text: "Streaks and a year grid for every habit"),
        Benefit(symbol: "bell.fill", text: "A reminder at your check-in time"),
        Benefit(symbol: "lock.fill", text: "Stays on your phone, no account"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .yearly
    /// Button title when the selected plan has no trial.
    static let cta = "Continue"
    static let footnote = "Cancel anytime in Settings. Charged to your Apple ID."
}
