import Foundation

/// Paywall copy and plans, shaped like the reference: a Free vs Pro table, a yearly plan with a
/// three-day trial up front, and an All Plans sheet with monthly, yearly and lifetime.
enum PaywallConfig {
    static let style: PaywallStyle = .custom
    static let headline = "Dayline Pro"
    static let features: [ProFeature] = [
        ProFeature(title: "Unlimited tasks", symbol: "infinity", free: true),
        ProFeature(title: "Inbox and timeline", symbol: "tray.full", free: true),
        ProFeature(title: "Recurring tasks", symbol: "repeat", free: false),
        ProFeature(title: "Custom alerts", symbol: "bell.badge", free: false),
        ProFeature(title: "\(TaskSymbols.all.count)+ task icons", symbol: "square.grid.3x3", free: false),
    ]
    /// "How your free trial works".
    static let trialSteps: [(symbol: String, title: String, text: String)] = [
        ("lock.open.fill", "Today", "Every Pro feature unlocks."),
        ("bell.fill", "Day 2", "We remind you the trial is ending, if you ask us to."),
        ("star.fill", "Day 3", "The yearly plan starts. Cancel any time before."),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 4.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 14.99, trialDays: 3),
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime", period: "", mockPrice: 49.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Subscriptions renew automatically until cancelled in your App Store settings. Cancel anytime."
}
