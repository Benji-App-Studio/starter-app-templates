import Foundation

/// The hard paywall's words and plans. Prices here are only what the mock purchase shows;
/// real prices come from the App Store through RevenueCat.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Breathe better with \(AppConfig.name)"
    static let subheadline = "Try everything free for 7 days."
    static let benefits: [Benefit] = [
        Benefit(symbol: "moon.zzz", text: "Fall asleep more easily with slow evening breaths"),
        Benefit(symbol: "wind", text: "Take the edge off stress in a few minutes"),
        Benefit(symbol: "sun.max", text: "Find steady energy and focus for the day"),
    ]
    /// Plain facts about what is inside, in place of reviews and press logos.
    static let facts: [(value: String, label: String)] = [
        ("\(Catalog.exercises.count)", "exercises"),
        ("\(Catalog.routines.count)", "routines"),
        ("100%", "offline"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 49.99, trialDays: 7),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 9.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Payment is charged to your Apple ID. Cancel anytime in Settings, at least a day before a free trial ends."
}
