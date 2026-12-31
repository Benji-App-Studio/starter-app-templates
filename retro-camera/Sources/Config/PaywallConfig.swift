import Foundation

/// Paywall copy, plans and mock prices.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Develop everything"
    static let subheadline = "Every film and camera, light leak, border and mix, and your own saved looks."
    /// The weekly plan carries the free trial; the yearly plan has none.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 6.99, trialDays: 3),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99),
    ]
    static let defaultPlan: PlanID = .weekly
    static let footnote = "Cancel anytime in Settings. Payment is charged to your Apple ID."

    /// The first step of the paywall chain after onboarding.
    static let offerTitle = "Try the whole darkroom, free"
    static let reminderTitle = "Set a reminder before your free trial ends"
    static let reminderBody = "One notification the day before you would be charged. Cancel any time before then."
}
