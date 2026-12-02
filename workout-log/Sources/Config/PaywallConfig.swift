import Foundation

/// The paywall copy and plans. Research price pattern for workout logs (Hevy, Strong): $2.99–4.99 a
/// month, $23.99–29.99 a year, no trial. The template keeps the weekly and yearly packages; set the
/// real prices in App Store Connect.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Log it. Beat it."
    static let subheadline = "Every set, rest and record, kept on this phone."
    static let benefits: [Benefit] = [
        Benefit(symbol: "list.bullet.rectangle", title: "Unlimited routines", detail: "Any split, as many exercises as you need"),
        Benefit(symbol: "timer", title: "Rest timer that starts itself", detail: "Check a set and the clock is running"),
        Benefit(symbol: "trophy", title: "Personal records", detail: "Flagged the moment you beat one"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.49),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99),
    ]
    static let defaultPlan: PlanID = .yearly
    /// The button names what happens; `price` and `period` come from the selected plan.
    static func cta(price: String, period: String) -> String {
        "Start logging for \(price) a \(period)"
    }
    static let footnote = "Renews automatically. Cancel anytime in your App Store settings."
}
