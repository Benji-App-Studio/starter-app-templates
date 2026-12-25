import Foundation

/// Paywall copy and plans: four plans in a two-by-two grid, a per-day price on
/// each, and a free trial on the weekly plan. The paywall is soft; its X opens the app.
enum PaywallConfig {
    /// `{name}` is the dog's name from onboarding.
    static let headline = "{name}'s training plan is ready"
    static let subheadline = "Choose your plan"
    static let benefits: [Benefit] = [
        Benefit(symbol: "map", text: "A step-by-step plan built from your answers"),
        Benefit(symbol: "book", text: "Every lesson, command and troubleshooting program"),
        Benefit(symbol: "timer", text: "Guided practice for all 18 commands, with a timer"),
        Benefit(symbol: "leaf", text: "Every calming sound and wellbeing article"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .oneWeek, packageID: "$rc_weekly", title: "1 week", days: 7, badge: "FREE TRIAL",
                   mockPrice: 9.99, mockTrialDays: 3),
        PlanConfig(id: .threeMonths, packageID: "$rc_three_month", title: "3 months", days: 91, mockPrice: 29.99),
        PlanConfig(id: .sixMonths, packageID: "$rc_six_month", title: "6 months", days: 182, mockPrice: 39.99),
        PlanConfig(id: .twelveMonths, packageID: "$rc_annual", title: "1 year", days: 365, badge: "BEST VALUE",
                   mockPrice: 59.99),
    ]
    static let defaultPlan: PlanID = .oneWeek
    static let footnote = "Renews automatically until you cancel in your App Store settings. Cancel anytime."
}
