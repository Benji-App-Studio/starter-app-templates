import Foundation

/// Paywall copy and plans. `{plan}` in the headline becomes the plan from onboarding, e.g. "16:8".
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Your {plan} plan is ready"
    static let subheadline = "A ring, a timer, a streak. Nothing to log."
    static let benefits: [Benefit] = [
        Benefit(symbol: "circle.dashed", text: "Six plans, switch even mid-fast"),
        Benefit(symbol: "bell", text: "An alert the moment you reach the goal"),
        Benefit(symbol: "flame", text: "Streaks and every fast, kept on your phone"),
        Benefit(symbol: "moon", text: "Dark and quiet, easy to check at 11 PM"),
    ]
    /// No free trial, as in the research for this niche. Set `trialDays` on a plan to show one.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 4.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99),
    ]
    static let defaultPlan: PlanID = .yearly
    /// `{price}` and `{period}` become the selected plan's values.
    static let cta = "Start fasting for {price} a {period}"
    static let footnote = "Renews until you cancel in your App Store settings. Charged to your Apple ID."
}
