import Foundation

enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Keep the whole nest in one place"
    static let subheadline = "Feeds, sleep, diapers and your own recovery, kept privately on this phone."
    static let benefits: [Benefit] = [
        Benefit(art: "icon-bottle", text: "Unlimited feeds, sleep and diapers"),
        Benefit(art: "icon-baby", text: "Every child, and a page for you"),
        Benefit(art: "icon-reminder", text: "Reminders for feeds, naps and pumping"),
        Benefit(art: "icon-trends", text: "History, trends and growth"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 4.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime in Settings. Payment is charged to your Apple ID."
}
