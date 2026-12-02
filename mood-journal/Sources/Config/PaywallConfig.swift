import Foundation

enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Keep a year of you"
    static let subheadline = "Every day is kept, and the patterns show."
    static let benefits: [Benefit] = [
        Benefit(symbol: "square.grid.3x3", title: "Every day, kept", detail: "Unlimited check-ins and a year in pixels"),
        Benefit(symbol: "chart.xyaxis.line", title: "Patterns, not guesses", detail: "What lifts you and what weighs on you"),
        Benefit(symbol: "text.quote", title: "A prompt that fits you", detail: "Gratitude or free writing, your pick"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime in your App Store settings. Payment is charged to your Apple ID."
}
