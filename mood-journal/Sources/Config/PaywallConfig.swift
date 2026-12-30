import Foundation

enum PaywallConfig {
    /// `.custom` is the paywall in `Features/Paywall`; `.revenueCat` would show the dashboard paywall.
    static let style: PaywallStyle = .custom
    /// One weekly plan with a free trial.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 6.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .weekly
    /// What the subscription opens, and what is free anyway.
    static let benefits: [(symbol: String, text: String)] = [
        ("square.grid.2x2.fill", "All \(TestCatalog.all.count) tests and quizzes, with every result"),
        ("arrow.counterclockwise", "Take them again whenever you change"),
        ("heart.fill", "Your journal, routine and breathing stay free"),
    ]
    static let noCommitment = "No commitment. Cancel anytime."
    static let secured = "Secured with the App Store"
    static let footnote = "Payment is charged to your Apple ID when the trial ends unless you cancel at least a day before."

    /// What stays free without a subscription.
    static let freeTests: Set<String> = ["personality", "season"]
}
