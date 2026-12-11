import Foundation

/// Paywall copy and plans, following the reference's four pages: try it free, a reminder before the
/// trial ends, how the trial works, then choose a plan. Soft: the X opens the app.
enum PaywallConfig {
    static let introTitle = "We want you to try \(AppConfig.name) for free."
    static let noPaymentNow = "No payment due now"
    static let reminderTitle = "Set a reminder before your free trial ends"
    static let reminderSubtitle = "We'll send a notification the day before, so there are no surprises."
    static let timelineTitle = "How does your free trial work?"
    static let offerTitle = "Choose your plan"
    static let offerSubtitle = "Unlock every tuning, course and chord game."
    static let benefits: [Benefit] = [
        Benefit(symbol: "tuningfork", text: "Every alternate tuning for 7 instruments"),
        Benefit(symbol: "graduationcap.fill", text: "All six guitar courses"),
        Benefit(symbol: "square.grid.3x3.fill", text: "All nine chord game sets"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", days: 7, badge: "FREE TRIAL",
                   mockPrice: 6.99, mockTrialDays: 3),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", days: 365, badge: "BEST VALUE",
                   mockPrice: 29.99),
    ]
    /// The plan the trial switch turns on, and the one picked when the offer opens.
    static let defaultPlan: PlanID = .weekly
    static let trialOnTitle = "Free trial enabled"
    static let trialOffTitle = "Enable free trial"
    static let trialDetail = "No commitment, cancel anytime."
    static let footnote = "Renews automatically until you cancel in your App Store settings."
}
