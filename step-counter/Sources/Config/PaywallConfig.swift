import Foundation

/// Paywall copy and plans. Only features the app really has are listed.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Get your 7-day free trial"
    static let benefitsTitle = "What you'll get"
    static let benefits: [Benefit] = [
        Benefit(symbol: "chart.bar.xaxis", text: "Insights by day, week, month and year"),
        Benefit(symbol: "target", text: "Step, calorie and distance goals"),
        Benefit(symbol: "map", text: "Workouts with a GPS route"),
        Benefit(symbol: "flame", text: "Streaks, awards and challenges"),
        Benefit(symbol: "scalemass", text: "Weight log with BMI"),
        Benefit(symbol: "bell.badge", text: "Daily walking reminders"),
    ]
    static let plansTitle = "Select your plan"
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "12 months", period: "year", mockPrice: 32.99, trialDays: 7),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "1 month", period: "month", mockPrice: 5.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static let promiseTitle = "Your steps stay yours"
    static let promiseBody = "No account, no sign-in. Everything Stridely counts is kept on this phone."
    static let footnote = "Cancel anytime · No commitment"
}
