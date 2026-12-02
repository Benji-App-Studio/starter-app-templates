import Foundation

enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    /// The headline, with the dial length from onboarding.
    static func headline(minutes: Int) -> String { "Your \(minutes)-minute dial is ready" }
    static let subheadline = "Start the first session right after this."
    static let benefits: [Benefit] = [
        Benefit(symbol: "timer", text: "Unlimited sessions, each with a label"),
        Benefit(symbol: "calendar", text: "Day and week totals, and a streak"),
        Benefit(symbol: "bell", text: "An alert when the dial runs out"),
        Benefit(symbol: "slider.horizontal.3", text: "Your own focus and break lengths"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel any time in your App Store settings. Payment is charged to your Apple ID."
}
