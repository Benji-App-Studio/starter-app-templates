import Foundation

/// The words and the plans of the paywall.
enum PaywallConfig {
    static let style: PaywallStyle = .custom
    /// Only what the app really has and really locks.
    static let features: [ProFeature] = [
        ProFeature(title: "Repeats", text: "Every day, every week, every month.", symbol: "repeat"),
        ProFeature(title: "Your own alerts", text: "As many as you like, any time before.", symbol: "bell.badge.fill"),
        ProFeature(title: "All \(TaskSymbols.all.count) signs", text: "Free has \(TaskSymbols.freeCount) of them.", symbol: "star.square.on.square.fill"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 14.99, trialDays: 3),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 4.99),
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime", period: "", mockPrice: 49.99),
    ]
    static let defaultPlan: PlanID = .yearly
}
