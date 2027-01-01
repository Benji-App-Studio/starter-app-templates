import Foundation

/// Paywall copy, Pro features and plans. The paywall is soft: it can be closed, and the free tier
/// keeps up to `freeHabitLimit` habits.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    /// What Pro adds, in the order of the price page. Each line is something the app does today.
    static let benefits = [
        "As many habits as you want",
        "Habits to stop, with a number you allow",
        "Month and year for every habit",
        "This week against your best week",
        "Your moods as a line over time",
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99, trialDays: 7),
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
    ]
    static let defaultPlan: PlanID = .yearly
    /// Habits the free tier keeps active at once.
    static let freeHabitLimit = 3
    /// The button, without and with a free trial.
    static let cta = "Subscribe"
    static let trialCTA = "Start free trial"
}
