import Foundation

/// Plans and words for Hushday Plus. The paywall is soft: it can be closed, and the diary,
/// history and doctor report stay free. One yearly plan starts with a free week.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "A welcome gift for your first week"
    static let subheadline = "See your patterns with Hushday Plus. Logging, history and the doctor report stay free."
    /// The plan cards, in order.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", days: 30, mockPrice: 12.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Annual", period: "year", days: 365,
                   mockPrice: 62.99, badge: "Save 60%"),
        PlanConfig(id: .yearlyTrial, packageID: "annual_trial", title: "Annual, 7 days free", period: "year",
                   days: 365, mockPrice: 89.99, trialDays: 7),
    ]
    static let allPlans = plans
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Renews automatically each period until you cancel. Cancel anytime in Settings. Payment is charged to your Apple ID. With the free week, you are charged when it ends unless you cancel at least 24 hours before."
    /// What Plus adds, for the feature carousel and the upgrade sheet.
    static let features: [PlusFeature] = [
        PlusFeature(symbol: "sparkle.magnifyingglass", title: "See what comes before an attack",
                    detail: "Triggers and symptoms you log, ranked by how often they show up."),
        PlusFeature(symbol: "hand.thumbsup", title: "Remember what you marked as helpful",
                    detail: "Every medication and relief you rated, side by side."),
        PlusFeature(symbol: "clock", title: "Spot your timing",
                    detail: "Time of day, weekday and where the pain sits, from your own entries."),
        PlusFeature(symbol: "map", title: "Guided diary programs",
                    detail: "Short step-by-step plans to build the habit and prepare for appointments."),
    ]
}
