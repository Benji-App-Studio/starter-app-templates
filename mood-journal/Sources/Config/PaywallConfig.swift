import Foundation

enum PaywallConfig {
    /// `.custom` is the paywall in `Features/Paywall`; `.revenueCat` would show the dashboard paywall.
    static let style: PaywallStyle = .custom
    /// One weekly plan with a free trial, as the reference app sells it.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 6.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .weekly
    static let noCommitment = "No commitment. Cancel anytime."
    static let secured = "Secured with the App Store"
    static let footnote = "Payment is charged to your Apple ID when the trial ends unless you cancel at least a day before."
    /// The trial-guide card that warns before the trial ends, counted back from its last day.
    static let reminderDayOffset = 2

    /// What stays free without a subscription.
    static let freeTests: Set<String> = ["personality", "season"]
}
