import Foundation

/// Paywall copy, Pro features and plans. The paywall is soft: it can be closed, and the free tier
/// keeps up to `freeHabitLimit` habits.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Unlock Daily Dots Pro"
    static let subheadline = "Build every habit you want, and see how far you have come."
    /// Three short, neutral lines under the hero. Edit to match what you can honestly say.
    static let proof = ["Private by design", "No account needed", "Cancel anytime"]
    static let benefits: [Benefit] = [
        Benefit(symbol: "infinity", text: "Unlimited habits"),
        Benefit(symbol: "arrow.uturn.down.circle.fill", text: "Quit habits with a daily allowance"),
        Benefit(symbol: "calendar", text: "Monthly and yearly reports"),
        Benefit(symbol: "flag.checkered", text: "Race your past self in Group"),
        Benefit(symbol: "face.smiling.inverse", text: "Mood history and stress meter"),
        Benefit(symbol: "lock.fill", text: "Stays on your phone"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99, trialDays: 7),
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
    ]
    static let defaultPlan: PlanID = .yearly
    /// Habits the free tier keeps active at once.
    static let freeHabitLimit = 3
    /// Button title when the selected plan has no trial.
    static let cta = "Continue"
    static let trialCTA = "Start Free Trial"
    static let trialNote = "No payment now. Cancel anytime."
    static let footnote = "Cancel anytime in Settings. Charged to your Apple ID."
}
