import Foundation

enum PaywallConfig {
    /// The label paywall in `Features/Paywall` by default. Set `.revenueCat` to show the paywall you
    /// design in the RevenueCat dashboard instead (needs a key; without one the custom paywall is used).
    static let style: PaywallStyle = .custom
    /// `{target}` is replaced with the daily calorie target from onboarding.
    static let headline = "Your {target} kcal plan is ready"
    static let subheadline = "Log a meal in seconds. The ring keeps you honest."
    static let benefits: [Benefit] = [
        Benefit(text: "Food logging", value: "Unlimited"),
        Benefit(text: "Daily target from your goal", value: "{target} kcal"),
        Benefit(text: "Protein, carbs and fat rings", value: "", showsMacroKeys: true),
        Benefit(text: "Every day in detail", value: "Two-week chart"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 5.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 3),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime in your App Store settings. Payment is charged to your Apple ID."
}
