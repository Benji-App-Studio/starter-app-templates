import Foundation

enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Your plan is ready"
    static let subheadline = "Log in three taps. End the month with money left."
    static let benefits: [Benefit] = [
        Benefit(symbol: "infinity", text: "Unlimited expenses and history"),
        Benefit(symbol: "chart.line.uptrend.xyaxis", text: "A daily number that moves with you"),
        Benefit(symbol: "chart.bar", text: "Monthly reports by category"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime in your App Store settings. Payment is charged to your Apple ID."
}
