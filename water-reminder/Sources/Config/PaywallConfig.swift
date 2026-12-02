import Foundation

/// Paywall copy and plans. Prices here are only for the mock purchase; real prices come from the store.
enum PaywallConfig {
    /// `.custom` shows the built-in paywall even with a RevenueCat key; `.revenueCat` shows the one
    /// designed in the RevenueCat dashboard when a key is set.
    static let style: PaywallStyle = .custom
    static let headline = "Your plan is ready"
    static let subheadline = "\(AppConfig.name) keeps the glass filling until the goal is met."

    /// `window` is the reminder window, e.g. "8:00 to 22:00".
    static func benefits(window: String) -> [Benefit] {
        [
            Benefit(symbol: "bell", text: "Gentle reminders from \(window)"),
            Benefit(symbol: "drop", text: "One tap for every cup you drink"),
            Benefit(symbol: "chart.bar", text: "A week chart and a streak to keep"),
            Benefit(symbol: "scalemass", text: "A goal built from your three answers"),
        ]
    }

    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 1.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 19.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime in your App Store settings. Payment is charged to your Apple ID."
}
